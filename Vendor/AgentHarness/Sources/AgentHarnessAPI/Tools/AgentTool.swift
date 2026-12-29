public protocol AgentTool<Action> {
    associatedtype Action
    associatedtype Arguments: Decodable
    associatedtype Name: AgentToolName<Self>
    associatedtype ParameterSchema: Encodable, Sendable

    static var name: Name { get }
    var toolDescription: String { get }
    var parameterSchema: ParameterSchema { get }

    func action(for arguments: Arguments) throws -> Action
    func rejection(for error: any Error) throws -> AgentToolResult?
}

public extension AgentTool {
    func rejection(for _: any Error) throws -> AgentToolResult? {
        nil
    }
}
