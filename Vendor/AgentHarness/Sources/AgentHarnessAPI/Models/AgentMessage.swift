public enum AgentMessage: Sendable {
    case user(User)
    case assistant(AgentModelResponse)
    case tool(Tool)

    public struct User: Sendable {
        public package(set) var content: [AgentContent]

        public init(content: [AgentContent]) {
            self.content = content
        }
    }

    public struct Tool: Sendable {
        public let call: AgentToolCall
        public package(set) var content: [AgentContent]

        public init(call: AgentToolCall, content: [AgentContent]) {
            self.call = call
            self.content = content
        }
    }
}
