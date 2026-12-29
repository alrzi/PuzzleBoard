import AgentHarnessAPI
import Testing

struct TextModel: AgentModel {
    func respond(to request: AgentModelRequest) async throws -> AgentModelResponse {
        #expect(request.modelID == "text-model")
        let priorToolIDs = request.messages.compactMap { message -> String? in
            guard case let .tool(tool) = message else {
                return nil
            }
            return tool.call.id
        }
        #expect(priorToolIDs == ["read-1", "edit-1"])
        return AgentModelResponse(text: "Two blocks were connected")
    }
}
