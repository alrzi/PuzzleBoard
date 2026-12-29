// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation
import Observation
import VoiceDictation

@Observable
public final class QuestionComposerModel {
    enum Work {
        case start
        case finish
    }

    enum State {
        case editing(LocalizedStringResource?)
        case preparing
        case listening(level: Float, transcript: String)
        case finishing(String)

        var work: Work? {
            switch self {
            case .preparing: .start
            case .finishing: .finish
            case .editing, .listening: nil
            }
        }
    }

    private let dictation: any VoiceDictating
    private(set) var state = State.editing(nil)
    public var question = ""

    public var isEditing: Bool {
        state.isEditing
    }

    var canSend: Bool {
        isEditing && !question.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    public init(dictation: any VoiceDictating) {
        self.dictation = dictation
    }

    public func suggestionTapped(_ text: String) {
        guard isEditing else {
            return
        }
        question = text
    }

    public func restoreIfEmpty(_ text: String) {
        if isEditing, question.isEmpty {
            question = text
        }
    }

    public func sendTapped(onSubmitted: (String) -> Void) {
        guard canSend else {
            return
        }
        onSubmitted(takeQuestion(question))
    }

    public func recordTapped() {
        guard isEditing else {
            return
        }
        state = .preparing
    }

    func stopTapped() {
        guard case let .listening(_, transcript) = state else {
            return
        }
        state = .finishing(transcript)
        dictation.stop()
    }

    public func cancelTapped() {
        if !isEditing {
            state = .editing(nil)
            dictation.cancel()
        }
    }

    func workStarted(onSubmitted: @escaping (String) -> Void) async {
        switch state {
        case .preparing:
            await startRecording(onSubmitted: onSubmitted)

        case .finishing:
            try? await Task.sleep(for: .seconds(3))
            guard !Task.isCancelled, case .finishing = state else {
                return
            }
            dictation.cancel()
            state = .editing(.voiceError)

        default:
            break
        }
    }

    private func startRecording(onSubmitted: @escaping (String) -> Void) async {
        do {
            try await dictation.start(
                onTranscript: { [weak self] text in self?.transcriptChanged(text) },
                onAudioLevel: { [weak self] level in
                    if case let .listening(_, text) = self?.state {
                        self?.state = .listening(level: level, transcript: text)
                    }
                },
                onFinish: { [weak self] in
                    if let text = self?.recordingFinished() {
                        onSubmitted(text)
                    }
                },
                onError: { [weak self] _ in self?.state = .editing(.voiceError) },
            )
            guard !Task.isCancelled, case .preparing = state else {
                dictation.cancel()
                return
            }
            state = .listening(level: 0, transcript: "")
        }
        catch {
            guard !Task.isCancelled, case .preparing = state else {
                return
            }
            state = .editing(error as? DictationError == .denied ? .permissionError : .voiceError)
        }
    }

    private func transcriptChanged(_ text: String) {
        switch state {
        case let .listening(level, _): state = .listening(level: level, transcript: text)
        case .finishing: state = .finishing(text)
        default: break
        }
    }

    private func recordingFinished() -> String? {
        switch state {
        case let .listening(_, text), let .finishing(text):
            let speech = text.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !speech.isEmpty else {
                state = .editing(.voiceError)
                return nil
            }
            return takeQuestion(question.isEmpty ? speech : question + " " + speech)

        default:
            return nil
        }
    }

    private func takeQuestion(_ text: String) -> String {
        state = .editing(nil)
        question.removeAll()
        return text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

private extension QuestionComposerModel.State {
    var isEditing: Bool {
        if case .editing = self {
            return true
        }
        return false
    }
}
