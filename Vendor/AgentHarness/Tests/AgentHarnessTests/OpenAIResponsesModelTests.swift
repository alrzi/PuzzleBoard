import AgentHarness
import AgentHarnessAPI
import AgentHarnessOpenAI
import AgentHarnessOpenAIAPI
import Foundation
import Testing

@Suite("OpenAI Responses adapter")
struct OpenAIResponsesModelTests {
    @Test(arguments: [nil, "calendar"] as [String?])
    func `uses the configured namespace for tools and reconstructed calls`(namespaceName: String?) async throws {
        // Given
        var requestBody: Data?
        let namespace = namespaceName.map { OpenAIToolNamespace(name: $0, description: "Scheduling") }
        let model = AgentHarnessFactory.makeOpenAIModel(namespace: namespace) { body, read in
            requestBody = body
            return try await read(SessionBytes.stream(#"data: {"type":"response.completed","response":{"output":[]}}"# + "\n\n"))
        }
        let call = AgentToolCall(id: "call-1", name: "schedule", argumentsJSON: "{}")
        let tool = AgentToolDefinition(name: "schedule", description: "Schedule", parameters: ["type": "object"])

        // When
        _ = try await model.respond(to: request(
            messages: [
                .assistant(.init(toolCalls: [call])),
                .tool(.init(call: call, content: [.text(.init(value: "OK"))])),
            ],
            tools: [tool],
        ))

        // Then
        let body = try #require(requestBody)
        let object = try #require(JSONSerialization.jsonObject(with: body) as? [String: Any])
        let encodedTool = try #require((object["tools"] as? [[String: Any]])?.first)
        if let namespaceName {
            #expect(encodedTool["name"] as? String == namespaceName)
            #expect((encodedTool["tools"] as? [[String: Any]])?.first?["name"] as? String == "schedule")
        }
        else {
            #expect(encodedTool["type"] as? String == "function")
            #expect(encodedTool["name"] as? String == "schedule")
        }
        let encodedCall = try #require((object["input"] as? [[String: Any]])?.first)
        #expect(encodedCall["namespace"] as? String == namespaceName)
        #expect(encodedCall["call_id"] as? String == "call-1")
    }

    @Test
    func `decodes message parts and calls and preserves opaque output on the next request`() async throws {
        // Given
        let items = #"""
        [{"type":"message","content":[{"type":"output_text","text":"one"},{"type":"refusal","refusal":"two"},{"type":"future","text":"hidden"}],"extra":true},
         {"type":"reasoning","encrypted_content":"opaque","future_integer":18446744073709551615},
         {"type":"function_call","call_id":"c1","name":"edit","arguments":"{}"},
         {"type":"future_tool","nested":[false,null,{"x":1}]}]
        """#
        let original = try #require(JSONSerialization.jsonObject(with: Data(items.utf8)) as? NSArray)
        let event = try JSONSerialization.data(withJSONObject: [
            "type": "response.completed",
            "response": ["output": original],
        ])
        let json = try #require(String(data: event, encoding: .utf8))
        var requestBodies: [Data] = []
        let model = AgentHarnessFactory.makeOpenAIModel { body, read in
            requestBodies.append(body)
            return try await read(SessionBytes.stream(": ping\r\n\r\ndata: " + json + "\r\n\r\n"))
        }

        // When
        let first = try await model.respond(to: request())

        // Then
        #expect(first.text == "one\ntwo")
        #expect(first.refused)
        let call = try #require(first.toolCalls.first)
        #expect(call.id == "c1")
        #expect(call.name == "edit")
        #expect(call.argumentsJSON == "{}")

        // When
        _ = try await model.respond(to: request(messages: [
            .user(.init(content: [.text(.init(value: "edit"))])),
            .assistant(first),
            .tool(.init(call: call, content: [.text(.init(value: "OK"))])),
        ]))

        // Then
        try #require(requestBodies.count == 2)
        let body = try #require(requestBodies.last)
        let object = try #require(JSONSerialization.jsonObject(with: body) as? [String: Any])
        let input = try #require(object["input"] as? [[String: Any]])
        try #require(input.count == 6)
        #expect(input.first?["role"] as? String == "user")
        #expect(NSArray(array: Array(input[1...4])).isEqual(original))
        #expect(input.last?["call_id"] as? String == "c1")
    }

    @Test
    func `propagates provider failure codes`() async throws {
        // Given
        let model = AgentHarnessFactory.makeOpenAIModel { _, read in
            try await read(SessionBytes.stream(#"data: {"type":"response.failed","response":{"error":{"code":"quota"}}}"# + "\n\n"))
        }

        // When
        do {
            _ = try await model.respond(to: request())
            Issue.record("Expected a provider failure")
        }
        catch let AgentRunError.modelResponseFailed(code) {
            // Then
            #expect(code == "quota")
        }
    }

    @Test
    func `a session runs the OpenAI adapter and its tool on the callers actor`() async throws {
        // Given
        let owner = SessionOwner()

        // When
        let result = try await owner.run()

        // Then
        #expect(result == .reply(.init(text: "Done", didCommit: true)))
    }
}

private func request(messages: [AgentMessage] = [], tools: [AgentToolDefinition] = []) -> AgentModelRequest {
    AgentModelRequest(modelID: "test", instructions: "Help schedule", messages: messages, tools: tools)
}

private actor SessionOwner {
    func run() async throws -> AgentRunResult {
        let model = makeModel()
        let tools = AgentHarnessFactory.makeTools(tools: [GreetTool()]) { (action: String, _: Void) in
            self.preconditionIsolated()
            #expect(action == "Hello, Sam")
            return AgentToolResult(content: [.text(.init(value: action))], didCommit: true)
        }
        var session = AgentHarnessFactory.makeSession(
            modelForID: { _ in
                self.preconditionIsolated()
                return model
            },
            tools: tools,
            instructions: "",
            maxRounds: 2,
        )
        return try await session.run([.text(.init(value: "Greet Sam"))], modelID: "test", context: ())
    }

    private nonisolated func makeModel() -> some AgentModel {
        AgentHarnessFactory.makeOpenAIModel { body, read in
            self.preconditionIsolated()
            let object = try #require(JSONSerialization.jsonObject(with: body) as? [String: Any])
            let input = try #require(object["input"] as? [[String: Any]])
            let output = input.last?["type"] as? String == "function_call_output"
                ? #"{"type":"message","content":[{"type":"output_text","text":"Done"}]}"#
                : #"{"type":"function_call","name":"greet","call_id":"1","arguments":"{\"name\":\"Sam\"}"}"#
            let event = "data: {\"type\":\"response.completed\",\"response\":{\"output\":[" + output + "]}}\n\n"
            let response = try await read(SessionBytes(event))
            self.preconditionIsolated()
            return response
        }
    }
}
