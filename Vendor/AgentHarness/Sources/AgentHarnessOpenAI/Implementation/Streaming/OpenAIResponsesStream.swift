import AgentHarnessAPI
import Foundation

struct OpenAIResponsesStream {
    private let decoder: JSONDecoder

    init() {
        decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
    }

    func response<S: AsyncSequence>(from bytes: S) async throws -> AgentModelResponse where S.Element == UInt8 {
        var parser = SSEDataParser()
        for try await byte in bytes {
            guard let data = parser.append(byte) else {
                continue
            }
            switch try decoder.decode(Event.self, from: data) {
            case let .completed(output): return try output.modelResponse(replay: OpenAIReplay.capture(from: data))
            case let .failed(code): throw AgentRunError.modelResponseFailed(code: code)
            case .other: continue
            }
        }
        throw AgentRunError.modelResponseFailed(code: nil)
    }
}

private extension OpenAIResponsesStream {
    enum Event: Decodable {
        case completed(Response)
        case failed(String?)
        case other

        init(from decoder: any Decoder) throws {
            let fields = try decoder.container(keyedBy: Keys.self)
            switch try fields.decodeIfPresent(String.self, forKey: .type) {
            case "response.completed":
                guard let response = try fields.decodeIfPresent(Response.self, forKey: .response) else {
                    throw AgentRunError.modelResponseFailed(code: nil)
                }
                self = .completed(response)

            case "response.failed", "response.incomplete", "error":
                let response = try fields.decodeIfPresent(Failure.self, forKey: .response)
                self = try .failed(response?.error?.code ?? fields.decodeIfPresent(String.self, forKey: .code))

            default:
                self = .other
            }
        }

        private enum Keys: String, CodingKey {
            case type
            case response
            case code
        }

        private struct Failure: Decodable {
            let error: Detail?

            struct Detail: Decodable {
                let code: String?
            }
        }
    }

    struct Response: Decodable {
        let output: [OutputItem]?

        func modelResponse(replay: AgentModelReplay) throws -> AgentModelResponse {
            guard let output else {
                throw AgentRunError.modelResponseFailed(code: nil)
            }
            var text: [String] = []
            var refused = false
            var calls: [AgentToolCall] = []
            for item in output {
                switch item {
                case let .message(parts):
                    for part in parts {
                        switch part {
                        case let .text(value):
                            text.append(value)

                        case let .refusal(value):
                            text.append(value)
                            refused = true

                        case .other:
                            continue
                        }
                    }

                case let .functionCall(call):
                    calls.append(call)

                case .other:
                    continue
                }
            }
            return AgentModelResponse(
                text: text.joined(separator: "\n"),
                refused: refused,
                toolCalls: calls,
                replay: replay,
            )
        }
    }

    enum OutputItem: Decodable {
        case message([ContentPart])
        case functionCall(AgentToolCall)
        case other

        init(from decoder: any Decoder) throws {
            let fields = try decoder.container(keyedBy: Keys.self)
            switch try fields.decodeIfPresent(String.self, forKey: .type) {
            case "message":
                self = try .message(fields.decodeIfPresent([ContentPart].self, forKey: .content) ?? [])

            case "function_call":
                guard let call = try? FunctionCall(from: decoder)
                else {
                    throw AgentRunError.modelResponseFailed(code: nil)
                }
                self = .functionCall(AgentToolCall(
                    id: call.callId,
                    name: call.name,
                    argumentsJSON: call.arguments ?? "{}",
                ))

            default:
                self = .other
            }
        }

        private enum Keys: String, CodingKey {
            case type
            case content
        }

        private struct FunctionCall: Decodable {
            let callId: String
            let name: String
            let arguments: String?
        }
    }

    enum ContentPart: Decodable {
        case text(String)
        case refusal(String)
        case other

        init(from decoder: any Decoder) throws {
            let fields = try decoder.container(keyedBy: Keys.self)
            switch try fields.decodeIfPresent(String.self, forKey: .type) {
            case "output_text": self = try .text(fields.decode(String.self, forKey: .text))
            case "refusal": self = try .refusal(fields.decode(String.self, forKey: .refusal))
            default: self = .other
            }
        }

        private enum Keys: String, CodingKey {
            case type
            case text
            case refusal
        }
    }
}
