import AgentHarnessAPI
import Testing

struct ToolCallingModel: AgentModel {
    func respond(to request: AgentModelRequest) async throws -> AgentModelResponse {
        #expect(request.modelID == "tool-model")
        #expect(request.tools.map(\.name) == ["greet", "double"])
        if case let .tool(message)? = request.messages.last {
            if message.call.name == "greet" {
                let call = AgentToolCall(id: "edit-1", name: "double", argumentsJSON: #"{"value":3}"#)
                return AgentModelResponse(toolCalls: [call])
            }
            return AgentModelResponse(text: "Saved")
        }
        return AgentModelResponse(toolCalls: [.init(id: "read-1", name: "greet", argumentsJSON: #"{"name":"Sam"}"#)])
    }
}
