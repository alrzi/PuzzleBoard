import AgentHarnessAPI

public extension AgentHarnessFactory {
    static func makeTools<Action, Context>(
        tools: [any AgentTool<Action>],
        apply: @escaping (Action, Context) async throws -> AgentToolResult,
    ) -> some AgentTools<Context> {
        AgentToolRegistry(tools: tools, apply: apply)
    }

    static func makeSession<Context>(
        model: any AgentModel,
        tools: any AgentTools<Context>,
        instructions: String,
        maxRounds: Int,
        retainImagesInHistory: Bool = true,
        initialHistory: [AgentMessage] = [],
    ) -> some AgentSession<Context> {
        DefaultAgentSession(
            model: .fixed(model),
            tools: tools,
            instructions: instructions,
            maxRounds: maxRounds,
            retainImagesInHistory: retainImagesInHistory,
            initialHistory: initialHistory,
        )
    }

    static func makeSession<Context>(
        modelForID: @escaping AgentModelResolver,
        tools: any AgentTools<Context>,
        instructions: String,
        maxRounds: Int,
        retainImagesInHistory: Bool = true,
    ) -> some AgentSession<Context> {
        DefaultAgentSession(
            model: .byID(modelForID),
            tools: tools,
            instructions: instructions,
            maxRounds: maxRounds,
            retainImagesInHistory: retainImagesInHistory,
            initialHistory: [],
        )
    }
}
