import AgentHarnessAPI
import AgentHarnessOpenAIAPI
import Foundation

struct OpenAIResponsesModel: AgentModel {
    private let namespace: OpenAIToolNamespace?
    private let send: (Data) async throws -> AgentModelResponse
    private let encoder = JSONEncoder()

    init(namespace: OpenAIToolNamespace?, send: @escaping (Data) async throws -> AgentModelResponse) {
        self.namespace = namespace
        self.send = send
    }

    func respond(to request: AgentModelRequest) async throws -> AgentModelResponse {
        let dto = OpenAIRequestDTO(request, namespace: namespace, encoder: encoder)
        let body = try dto.encoded()
        return try await send(body)
    }
}
