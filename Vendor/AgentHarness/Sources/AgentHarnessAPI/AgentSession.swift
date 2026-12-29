public protocol AgentSession<Context> {
    associatedtype Context

    mutating func run(
        _ content: [AgentContent],
        modelID: String,
        context: Context,
    ) async throws(AgentRunError) -> AgentRunResult
}
