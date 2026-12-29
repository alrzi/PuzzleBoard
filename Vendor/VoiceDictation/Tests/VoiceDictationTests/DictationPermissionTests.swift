// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import DevicePermissionsAPI
import Testing
import VoiceDictation

struct DictationPermissionTests {
    @Test
    func `microphone denial stops before speech and is never requested again`() async {
        let microphone = PermissionStub(.notDetermined)
        let speech = PermissionStub(.notDetermined)
        let dictation = SpeechDictation(microphone: microphone, speechRecognition: speech)

        for _ in 0..<2 {
            await #expect(throws: DictationError.denied) { try await start(dictation) }
        }

        #expect(microphone.requests == 1)
        #expect(speech.requests == 0)
    }

    @Test
    func `speech is requested after microphone approval`() async {
        let microphone = PermissionStub(.notDetermined)
        microphone.answer = .granted
        let speech = PermissionStub(.notDetermined)
        let dictation = SpeechDictation(microphone: microphone, speechRecognition: speech)

        await #expect(throws: DictationError.denied) { try await start(dictation) }

        #expect(microphone.requests == 1)
        #expect(speech.requests == 1)
    }

    @Test
    func `cancelling during microphone approval prevents the next prompt`() async {
        let microphone = PermissionStub(.notDetermined)
        microphone.answer = .granted
        let speech = PermissionStub(.notDetermined)
        let dictation = SpeechDictation(microphone: microphone, speechRecognition: speech)
        microphone.onRequest = { [weak dictation] in dictation?.cancel() }

        await #expect(throws: CancellationError.self) { try await start(dictation) }

        #expect(speech.requests == 0)
    }

    @Test(arguments: [PermissionStatus.granted, .denied])
    func `cancelling during speech authorization ignores the late response`(answer: PermissionStatus) async {
        let microphone = PermissionStub(.granted)
        let speech = PermissionStub(.notDetermined)
        speech.answer = answer
        let dictation = SpeechDictation(microphone: microphone, speechRecognition: speech)
        speech.onRequest = { [weak dictation] in dictation?.cancel() }

        await #expect(throws: CancellationError.self) { try await start(dictation) }

        #expect(speech.requests == 1)
    }

    @Test
    func `an unavailable speech service does not prompt`() async {
        let microphone = PermissionStub(.granted)
        let speech = PermissionStub(.unavailable)
        let dictation = SpeechDictation(microphone: microphone, speechRecognition: speech)

        await #expect(throws: DictationError.unavailable) { try await start(dictation) }

        #expect(microphone.requests == 0)
        #expect(speech.requests == 0)
    }

    @Test
    func `cancelling the caller also cancels the pending permission task`() async {
        let microphone = PermissionStub(.notDetermined)
        microphone.answer = .granted
        let speech = PermissionStub(.notDetermined)
        let dictation = SpeechDictation(microphone: microphone, speechRecognition: speech)
        let (requests, signal) = AsyncStream<Void>.makeStream()
        let (responses, response) = AsyncStream<Void>.makeStream()
        microphone.onRequest = {
            signal.yield()
            for await _ in responses {}
            #expect(Task.isCancelled)
        }
        let caller = Task { try await start(dictation) }
        var iterator = requests.makeAsyncIterator()
        _ = await iterator.next()

        caller.cancel()
        response.finish()

        await #expect(throws: CancellationError.self) { try await caller.value }
        #expect(speech.requests == 0)
    }

    @Test
    func `a late microphone response cannot clear a replacement authorization`() async {
        let microphone = PermissionStub(.notDetermined)
        microphone.answer = .granted
        let speech = PermissionStub(.notDetermined)
        let dictation = SpeechDictation(microphone: microphone, speechRecognition: speech)
        let (requests, signal) = AsyncStream<CheckedContinuation<Void, Never>>.makeStream()
        microphone.onRequest = {
            await withCheckedContinuation { continuation in
                signal.yield(continuation)
            }
        }
        var iterator = requests.makeAsyncIterator()
        let first = Task { try await start(dictation) }
        let firstResponse = await iterator.next()
        let second = Task { try await start(dictation) }
        let secondResponse = await iterator.next()

        firstResponse?.resume()
        await #expect(throws: CancellationError.self) { try await first.value }
        #expect(speech.requests == 0)
        secondResponse?.resume()
        await #expect(throws: DictationError.denied) { try await second.value }
        #expect(speech.requests == 1)
    }

    private func start(_ dictation: SpeechDictation) async throws {
        try await dictation.start(onTranscript: { _ in }, onAudioLevel: { _ in }, onFinish: {}, onError: { _ in })
    }
}
