public protocol VoiceDictating: AnyObject {
    func start(
        onTranscript: @escaping @MainActor (String) -> Void,
        onAudioLevel: @escaping @MainActor (Float) -> Void,
        onFinish: @escaping @MainActor () -> Void,
        onError: @escaping @MainActor (Error) -> Void,
    ) async throws
    func stop()
    func cancel()
}

public enum DictationError: Error {
    case denied
    case unavailable
}
