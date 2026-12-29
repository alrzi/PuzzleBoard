public struct AgentToolDefinition: Sendable {
    public let name: String
    public let description: String
    public let parameters: any Encodable & Sendable

    public init(name: String, description: String, parameters: any Encodable & Sendable) {
        self.name = name
        self.description = description
        self.parameters = parameters
    }
}
