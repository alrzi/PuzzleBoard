import AgentHarness
import AgentHarnessAPI
import Foundation
import Testing

@Suite("Agent sessions and model switching")
struct AgentHarnessTests {
    @Test
    func `runs tools with the same context and continues with another model`() async throws {
        // Given
        var contexts: [UUID] = []
        let tools = AgentHarnessFactory.makeTools(tools: [
            GreetTool(),
            DoubleTool(),
        ]) { (action: String, context: UUID) in
            contexts.append(context)
            return AgentToolResult(content: [.text(.init(value: action))], didCommit: action == "6")
        }
        let boardID = UUID()

        var harness = AgentHarnessFactory.makeSession(
            modelForID: { id in
                if id == "tool-model" {
                    return ToolCallingModel()
                }
                return TextModel()
            },
            tools: tools,
            instructions: "Use the current board.",
            maxRounds: 3,
        )

        // When
        let edited = try await harness.run(
            [.text(.init(value: "Connect two blocks"))],
            modelID: "tool-model",
            context: boardID,
        )

        // Then
        #expect(edited == .reply(.init(text: "Saved", didCommit: true)))
        #expect(contexts == [boardID, boardID])

        // When
        let reply = try await harness.run(
            [.text(.init(value: "Summarize the change"))],
            modelID: "text-model",
            context: boardID,
        )

        // Then
        #expect(reply == .reply(.init(text: "Two blocks were connected", didCommit: false)))
        #expect(contexts == [boardID, boardID])
    }

    @Test
    func `cancellation after a committed tool preserves the cancellation error`() async {
        // Given
        var committed: [String] = []
        let tools = AgentHarnessFactory.makeTools(tools: [GreetTool(), DoubleTool()]) { (action: String, _: Void) in
            if action == "6" {
                throw CancellationError()
            }
            committed.append(action)
            return AgentToolResult(content: [.text(.init(value: action))], didCommit: true)
        }
        var session = AgentHarnessFactory.makeSession(
            model: ToolCallingModel(),
            tools: tools,
            instructions: "",
            maxRounds: 3,
        )

        // When
        do {
            _ = try await session.run([.text(.init(value: "Greet and double"))], modelID: "tool-model", context: ())
            Issue.record("Expected cancellation")
        }
        catch {
            // Then
            guard case .underlying(is CancellationError) = error else {
                Issue.record(error)
                return
            }
        }
        #expect(committed == ["Hello, Sam"])
    }
}
