/// The identity verified for the current ChatGPT registration.
public struct ChatGPTAccount: Equatable, Sendable {
    public let subject: String

    public init(subject: String) {
        self.subject = subject
    }
}
