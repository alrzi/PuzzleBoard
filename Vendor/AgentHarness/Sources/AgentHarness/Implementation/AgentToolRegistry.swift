import AgentHarnessAPI

struct AgentToolRegistry<Action, Context>: AgentTools {
    private let tools: [any AgentTool<Action>]
    private let apply: (Action, Context) async throws -> AgentToolResult
    private let duplicateName: String?

    init(
        tools: [any AgentTool<Action>],
        apply: @escaping (Action, Context) async throws -> AgentToolResult,
    ) {
        self.apply = apply
        var names = Set<String>()
        duplicateName = tools.first { !names.insert($0.toolName).inserted }?.toolName
        self.tools = tools
    }

    func definitions() throws -> [AgentToolDefinition] {
        try validateNames()
        return tools.map { tool in
            AgentToolDefinition(
                name: tool.toolName,
                description: tool.toolDescription,
                parameters: tool.parameterSchema,
            )
        }
    }

    func execute(
        _ call: AgentToolCall,
        in context: Context,
    ) async throws -> AgentToolResult {
        try validateNames()
        guard let tool = tools.first(where: { $0.toolName == call.name }) else {
            throw AgentToolRegistryError.unknownTool(call.name)
        }
        do {
            let action = try tool.action(argumentsJSON: call.argumentsJSON)
            return try await apply(action, context)
        }
        catch {
            guard let result = try tool.rejection(for: error) else {
                throw error
            }
            return result
        }
    }
}

private extension AgentToolRegistry {
    func validateNames() throws(AgentToolRegistryError) {
        if let duplicateName {
            throw .duplicateToolName(duplicateName)
        }
    }
}
