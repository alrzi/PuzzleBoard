import AgentHarnessAPI
import Foundation

struct GreetTool: AgentTool {
    static let name: GreetToolName = .greet

    let toolDescription = "Greets a person"
    let parameterSchema = ["name": "string"]

    func action(for arguments: GreetToolArguments) -> String {
        "Hello, \(arguments.name)"
    }

    func rejection(for error: any Error) -> AgentToolResult? {
        switch error {
        case is DecodingError: .init(content: [.text(.init(value: "Invalid name"))], didCommit: false)
        case GreetToolError.rejected: .init(content: [.text(.init(value: "Greeting rejected"))], didCommit: false)
        default: nil
        }
    }
}
