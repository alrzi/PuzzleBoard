import AgentHarnessAPI
import Foundation

/// Keep the provider's original output items, including fields the typed response does not consume.
enum OpenAIReplay {
    static let format = "openai.responses"

    static func capture(from event: Data) throws -> AgentModelReplay {
        guard let envelope = try JSONSerialization.jsonObject(with: event) as? [String: Any],
              let response = envelope["response"] as? [String: Any],
              let output = response["output"] as? [Any]
        else {
            throw AgentRunError.modelResponseFailed(code: nil)
        }
        return try AgentModelReplay(format: format, data: JSONSerialization.data(withJSONObject: output))
    }

    static func insert(_ replays: [(offset: Int, data: Data)], into body: Data) throws -> Data {
        guard var object = try JSONSerialization.jsonObject(with: body) as? [String: Any],
              var input = object["input"] as? [Any]
        else {
            throw AgentRunError.modelResponseFailed(code: nil)
        }
        // Later insertions first keep the original offsets valid, including adjacent assistant turns.
        for (offset, data) in replays.reversed() {
            guard let items = try JSONSerialization.jsonObject(with: data) as? [Any] else {
                throw AgentRunError.modelResponseFailed(code: nil)
            }
            input.insert(contentsOf: items, at: offset)
        }
        object["input"] = input
        return try JSONSerialization.data(withJSONObject: object)
    }
}
