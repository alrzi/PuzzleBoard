public struct AgentToolResult: Sendable {
    public let content: [AgentContent]
    public let didCommit: Bool

    public init(content: [AgentContent], didCommit: Bool) {
        self.content = content
        self.didCommit = didCommit
    }
}
