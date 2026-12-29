public struct AgentModelRequest: Sendable {
    public let modelID: String
    public let instructions: String
    public let messages: [AgentMessage]
    public let tools: [AgentToolDefinition]

    package init(modelID: String, instructions: String, messages: [AgentMessage], tools: [AgentToolDefinition]) {
        self.modelID = modelID
        self.instructions = instructions
        self.messages = messages
        self.tools = tools
    }
}
