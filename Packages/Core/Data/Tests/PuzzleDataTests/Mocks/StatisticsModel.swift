// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentHarnessAPI

final class StatisticsModel: AgentModel {
    private(set) var requests: [AgentModelRequest] = []
    private let arguments: String?
    private let toolName: String
    private let reply: String?

    convenience init(arguments: String?) {
        self.init(arguments: arguments, reply: nil)
    }

    init(arguments: String?, reply: String?) {
        toolName = "read_training_statistics"
        self.reply = reply
        self.arguments = arguments
    }

    init(capabilitiesReply: String) {
        toolName = "list_capabilities"
        reply = capabilitiesReply
        arguments = "{}"
    }

    init(directReply: String) {
        toolName = ""
        reply = directReply
        arguments = nil
    }

    func respond(to request: AgentModelRequest) async throws -> AgentModelResponse {
        requests.append(request)
        guard let arguments else {
            return AgentModelResponse(text: reply ?? "Ungrounded report")
        }
        if case let .tool(tool) = request.messages.last {
            return AgentModelResponse(text: reply ?? tool.content.first?.textValue ?? "")
        }
        return AgentModelResponse(toolCalls: [
            AgentToolCall(id: "call_1", name: toolName, argumentsJSON: arguments),
        ])
    }
}
