public protocol AgentModel {
    func respond(to request: AgentModelRequest) async throws -> AgentModelResponse
}
