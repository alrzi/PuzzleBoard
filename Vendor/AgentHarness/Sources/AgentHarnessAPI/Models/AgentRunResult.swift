public enum AgentRunResult: Sendable, Equatable {
    case reply(Reply)
    case committedWithoutReply

    public struct Reply: Equatable, Sendable {
        public let text: String
        public let didCommit: Bool

        public init(text: String, didCommit: Bool) {
            self.text = text
            self.didCommit = didCommit
        }
    }
}
