public struct AgentModelResponse: Sendable {
    public let text: String
    public let refused: Bool
    public let toolCalls: [AgentToolCall]
    public let replay: AgentModelReplay?

    public init(
        text: String = "",
        refused: Bool = false,
        toolCalls: [AgentToolCall] = [],
        replay: AgentModelReplay? = nil,
    ) {
        self.text = text
        self.refused = refused
        self.toolCalls = toolCalls
        self.replay = replay
    }
}
