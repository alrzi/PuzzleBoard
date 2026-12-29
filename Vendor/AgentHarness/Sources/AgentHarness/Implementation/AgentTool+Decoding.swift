import AgentHarnessAPI
import Foundation

extension AgentTool {
    var toolName: String {
        Self.name.rawValue
    }

    func action(argumentsJSON: String) throws -> Action {
        let arguments = try ToolCoding.decoder.decode(Arguments.self, from: Data(argumentsJSON.utf8))
        return try action(for: arguments)
    }
}

private enum ToolCoding {
    static let decoder = JSONDecoder()
}
