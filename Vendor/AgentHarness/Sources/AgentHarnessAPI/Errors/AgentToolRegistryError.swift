public enum AgentToolRegistryError: Error, Equatable {
    case duplicateToolName(String)
    case unknownTool(String)
}
