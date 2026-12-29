// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentHarnessAPI

typealias ToolInvocation = () async throws -> AgentToolResult

struct FunctionTool<Parameters: FunctionParameters>: AgentTool {
    struct Name: AgentToolName {
        typealias Owner = FunctionTool

        let rawValue: String
    }

    struct Arguments: Decodable {
        let values: Parameters

        init(from decoder: any Decoder) throws {
            guard try JSONKeys(from: decoder).names == Set(Parameters.schema.required) else {
                throw DecodingError.dataCorrupted(.init(
                    codingPath: decoder.codingPath,
                    debugDescription: "Invalid tool arguments",
                ))
            }
            values = try Parameters(from: decoder)
        }
    }

    static var name: Name {
        Name(rawValue: Parameters.name)
    }

    private let handler: (Parameters) async throws -> String

    let toolDescription = Parameters.toolDescription
    let parameterSchema = Parameters.schema

    init(text handler: @escaping (Parameters) async throws -> String) {
        self.handler = handler
    }

    func action(for arguments: Arguments) -> ToolInvocation {
        {
            let text = try await handler(arguments.values)
            return AgentToolResult(content: [.text(.init(value: text))], didCommit: false)
        }
    }
}
