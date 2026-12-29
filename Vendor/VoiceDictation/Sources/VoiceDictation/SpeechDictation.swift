import AVFoundation
import DevicePermissionsAPI
import Foundation
import os
import Speech

public final class SpeechDictation: VoiceDictating {
    private let microphone: any MicrophonePermission
    private let speechRecognition: any SpeechRecognitionPermission
    private let engine = AVAudioEngine()
    private var phase = Phase.idle
    private var generation = UUID()
    private var transcript = DictationTranscript()

    public init(microphone: any MicrophonePermission, speechRecognition: any SpeechRecognitionPermission) {
        self.microphone = microphone
        self.speechRecognition = speechRecognition
    }

    public func start(
        onTranscript: @escaping @MainActor (String) -> Void,
        onAudioLevel: @escaping @MainActor (Float) -> Void,
        onFinish: @escaping @MainActor () -> Void,
        onError: @escaping @MainActor (Error) -> Void,
    ) async throws {
        cancel()
        transcript = DictationTranscript()
        let startGeneration = generation
        try await authorizeDictation(for: startGeneration)
        let language = Bundle.main.preferredLocalizations.first == "ru" ? "ru-RU" : "en-US"
        guard
            let recognizer = SFSpeechRecognizer(locale: Locale(identifier: language)),
            recognizer.isAvailable
        else {
            throw DictationError.unavailable
        }

        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.record, mode: .measurement)
        try? session.setAllowHapticsAndSystemSoundsDuringRecording(true)
        try session.setActive(true)

        let input = engine.inputNode
        let format = input.outputFormat(forBus: 0)
        guard format.sampleRate > 0, format.channelCount > 0 else {
            deactivateAudioSession()
            throw DictationError.unavailable
        }

        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        request.requiresOnDeviceRecognition = recognizer.supportsOnDeviceRecognition
        let task = recognizer.recognitionTask(
            with: request,
            resultHandler: Self.makeResultHandler { [weak self] text, start, end, final, error in
                guard let self, generation == startGeneration else {
                    return
                }
                if let text {
                    onTranscript(transcript.update(text: text, start: start, end: end))
                }
                guard generation == startGeneration, final || error != nil else {
                    return
                }
                cancel()
                if let error {
                    onError(error)
                }
                else {
                    onFinish()
                }
            },
        )
        let audioRequest = OSAllocatedUnfairLock<SFSpeechAudioBufferRecognitionRequest?>(uncheckedState: request)
        let recording = Recording(recognizer: recognizer, audioRequest: audioRequest, task: task)
        let publishLevel = makeAudioLevelPublisher(generation: startGeneration, onAudioLevel: onAudioLevel)
        input.installTap(onBus: 0, bufferSize: 2048, format: format) { @Sendable buffer, _ in
            audioRequest.withLockUnchecked { $0?.append(buffer) }
            publishLevel(Self.audioLevel(buffer))
        }
        engine.prepare()
        phase = .recording(recording)
        do {
            try engine.start()
        }
        catch {
            cancel()
            throw error
        }
    }

    public func stop() {
        switch phase {
        case let .recording(recording):
            stopAudio()
            phase = .finishing(recording)
            recording.endAudio()

        case .idle, .finishing:
            break
        }
    }

    public func cancel() {
        generation = UUID()
        switch phase {
        case let .recording(recording):
            stopAudio()
            recording.cancel()

        case let .finishing(recording):
            recording.cancel()

        case .idle:
            break
        }
        phase = .idle
    }

    private enum Phase {
        case idle
        case recording(Recording)
        case finishing(Recording)
    }

    private struct Recording {
        let recognizer: SFSpeechRecognizer
        let audioRequest: OSAllocatedUnfairLock<SFSpeechAudioBufferRecognitionRequest?>
        let task: SFSpeechRecognitionTask

        func endAudio() {
            let request = audioRequest.withLockUnchecked { request in
                let closingRequest = request
                request = nil
                return closingRequest
            }
            request?.endAudio()
        }

        func cancel() {
            audioRequest.withLock { $0 = nil }
            task.cancel()
        }
    }
}

// MARK: - Private

private extension SpeechDictation {
    func authorizeDictation(for startGeneration: UUID) async throws {
        do {
            try await microphone.authorize()
            try checkGeneration(startGeneration)
            try await speechRecognition.authorize()
            try checkGeneration(startGeneration)
        }
        catch let error as PermissionError {
            try checkGeneration(startGeneration)
            switch error {
            case .denied: throw DictationError.denied
            case .unavailable: throw DictationError.unavailable
            }
        }
    }

    func checkGeneration(_ expected: UUID) throws {
        guard generation == expected else {
            throw CancellationError()
        }
    }

    func stopAudio() {
        engine.stop()
        engine.inputNode.removeTap(onBus: 0)
        deactivateAudioSession()
    }

    func deactivateAudioSession() {
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    func makeAudioLevelPublisher(
        generation id: UUID,
        onAudioLevel: @escaping @MainActor (Float) -> Void,
    ) -> @Sendable (Float) -> Void {
        { [weak self] level in
            Task { @MainActor [weak self] in
                guard let self, generation == id, case .recording = phase else {
                    return
                }
                onAudioLevel(level)
            }
        }
    }

    nonisolated static func audioLevel(_ buffer: AVAudioPCMBuffer) -> Float {
        guard let samples = buffer.floatChannelData?[0], buffer.frameLength > 0 else {
            return 0
        }
        var squares: Float = 0
        let count = Int(buffer.frameLength)
        let sampleStride = buffer.stride
        for index in 0..<count {
            let sample = samples[index * sampleStride]
            squares += sample * sample
        }
        let rms = sqrt(squares / Float(count))
        let decibels = 20 * log10(max(rms, 0.0001))
        return min(1, max(0, (decibels + 55) / 45))
    }

    nonisolated static func makeResultHandler(
        _ handle: @escaping @MainActor @Sendable (String?, TimeInterval?, TimeInterval?, Bool, Error?) -> Void,
    ) -> (SFSpeechRecognitionResult?, Error?) -> Void {
        { result, error in
            let text = result?.bestTranscription.formattedString
            let segments = result?.bestTranscription.segments
            let start = segments?.first?.timestamp
            let end = segments?.last.map { $0.timestamp + $0.duration }
            let final = result?.isFinal ?? false

            Task { @MainActor in
                handle(text, start, end, final, error)
            }
        }
    }
}
