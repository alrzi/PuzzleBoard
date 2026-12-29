// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import VoiceDictation

final class StubDictation: VoiceDictating {
    var denied = false
    var result = "Best hour"
    private(set) var starts = 0
    private(set) var cancelled = false
    private var finish: (() -> Void)?
    private var transcript: ((String) -> Void)?

    func start(
        onTranscript: @escaping @MainActor (String) -> Void,
        onAudioLevel: @escaping @MainActor (Float) -> Void,
        onFinish: @escaping @MainActor () -> Void,
        onError: @escaping @MainActor (Error) -> Void,
    ) async throws {
        starts += 1
        guard !denied else {
            throw DictationError.denied
        }
        transcript = onTranscript
        finish = onFinish
    }

    func recognize(_ text: String) {
        transcript?(text)
    }

    func stop() {
        transcript?(result)
        let completed = finish
        transcript = nil
        finish = nil
        completed?()
    }

    func cancel() {
        cancelled = true
        transcript = nil
        finish = nil
    }
}
