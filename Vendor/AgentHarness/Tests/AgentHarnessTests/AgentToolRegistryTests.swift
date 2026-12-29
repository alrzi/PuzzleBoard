import AgentHarness
import AgentHarnessAPI
import Foundation
import Testing

@Suite("Tool registration and dispatch")
struct AgentToolRegistryTests {
    @Test
    func `publishes the registered tools and decodes their own arguments`() async throws {
        // Given
        let registry = registryForTest([GreetTool(), DoubleTool()])

        // When
        let definitions = try registry.definitions()

        // Then
        #expect(definitions.map(\.name) == ["greet", "double"])
        let first = try #require(definitions.first)
        let schema = try JSONDecoder().decode([String: String].self, from: JSONEncoder().encode(first.parameters))
        #expect(schema == ["name": "string"])

        // When
        let greeting = try await registry.execute(
            .init(id: "one", name: "greet", argumentsJSON: #"{"name":"Sam"}"#),
            in: (),
        )
        let doubled = try await registry.execute(
            .init(id: "two", name: "double", argumentsJSON: #"{"value":3}"#),
            in: (),
        )

        // Then
        #expect(greeting.text == "Hello, Sam")
        #expect(doubled.text == "6")
    }

    @Test
    func `reports unknown and duplicate tool names`() async throws {
        // Given
        let tools = [GreetTool()]

        // When
        let registry = registryForTest(tools)

        // Then
        await #expect(throws: AgentToolRegistryError.unknownTool("missing")) {
            try await registry.execute(.init(id: "one", name: "missing", argumentsJSON: "{}"), in: ())
        }

        // When
        let duplicate = registryForTest([GreetTool(), GreetTool()])

        // Then
        #expect(throws: AgentToolRegistryError.duplicateToolName("greet")) {
            try duplicate.definitions()
        }
        await #expect(throws: AgentToolRegistryError.duplicateToolName("greet")) {
            try await duplicate.execute(.init(id: "one", name: "greet", argumentsJSON: "{}"), in: ())
        }
    }

    @Test
    func `uses the selected tools recovery for decoding and execution errors`() async throws {
        // Given
        var executions = 0
        let registry = AgentHarnessFactory.makeTools(tools: [GreetTool(), DoubleTool()]) { (_: String, _: Void) in
            executions += 1
            throw GreetToolError.rejected
        }

        // When
        let invalid = try await registry.execute(
            .init(id: "one", name: "greet", argumentsJSON: #"{"name":3}"#),
            in: (),
        )

        // Then
        #expect(invalid.text == "Invalid name")
        #expect(executions == 0)

        // When
        let rejected = try await registry.execute(
            .init(id: "two", name: "greet", argumentsJSON: #"{"name":"Sam"}"#),
            in: (),
        )

        // Then
        #expect(rejected.text == "Greeting rejected")
        #expect(executions == 1)

        await #expect(throws: DecodingError.self) {
            try await registry.execute(
                .init(id: "three", name: "double", argumentsJSON: #"{"value":"three"}"#),
                in: (),
            )
        }
    }
}

private func registryForTest(_ tools: [any AgentTool<String>]) -> some AgentTools<Void> {
    AgentHarnessFactory.makeTools(tools: tools) { (value: String, _: Void) in
        AgentToolResult(content: [.text(.init(value: value))], didCommit: false)
    }
}

private extension AgentToolResult {
    var text: String? {
        content.first?.textValue
    }
}
