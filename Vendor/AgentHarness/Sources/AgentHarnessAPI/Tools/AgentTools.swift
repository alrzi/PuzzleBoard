public protocol AgentTools<Context> {
    associatedtype Context

    func definitions() throws -> [AgentToolDefinition]
    func execute(_ call: AgentToolCall, in context: Context) async throws -> AgentToolResult
}
