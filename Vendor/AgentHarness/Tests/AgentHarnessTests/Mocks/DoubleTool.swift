import AgentHarnessAPI
import Foundation

struct DoubleTool: AgentTool {
    static let name: DoubleToolName = .double

    let toolDescription = "Doubles a number"
    let parameterSchema = ["value": "integer"]

    func action(for arguments: DoubleToolArguments) -> String {
        String(arguments.value * 2)
    }
}
