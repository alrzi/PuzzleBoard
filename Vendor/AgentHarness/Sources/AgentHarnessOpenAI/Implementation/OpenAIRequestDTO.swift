import AgentHarnessAPI
import AgentHarnessOpenAIAPI
import Foundation

struct OpenAIRequestDTO {
    private let encoder: JSONEncoder
    private let request: AgentModelRequest
    private let namespace: OpenAIToolNamespace?

    init(_ request: AgentModelRequest, namespace: OpenAIToolNamespace?, encoder: JSONEncoder) {
        self.encoder = encoder
        self.request = request
        self.namespace = namespace
    }

    func encoded() throws -> Data {
        var body = Body(model: request.modelID, instructions: request.instructions, tools: tools)
        var replays: [(offset: Int, data: Data)] = []
        for message in request.messages {
            if let replay = message.openAIReplay {
                replays.append((body.input.count, replay))
            }
            else {
                body.input.append(contentsOf: InputItem.items(for: message, namespace: namespace?.name))
            }
        }
        let encoded = try encoder.encode(body)
        guard !replays.isEmpty else {
            return encoded
        }
        return try OpenAIReplay.insert(replays, into: encoded)
    }
}

private extension OpenAIRequestDTO {
    var tools: [Tool] {
        let functions = request.tools.map(Tool.function)
        if let namespace, !functions.isEmpty {
            return [.namespace(namespace, functions)]
        }
        return functions
    }

    struct Body: Encodable {
        let model: String
        let instructions: String
        let tools: [Tool]
        var input: [InputItem] = []
        let include = ["reasoning.encrypted_content"]
        let store = false
        let stream = true
        let parallelToolCalls = false

        enum CodingKeys: String, CodingKey {
            case model
            case instructions
            case tools
            case input
            case include
            case store
            case stream
            case parallelToolCalls = "parallel_tool_calls"
        }
    }

    enum Tool: Encodable {
        case function(AgentToolDefinition)
        case namespace(OpenAIToolNamespace, [Self])

        func encode(to encoder: any Encoder) throws {
            var fields = encoder.container(keyedBy: Keys.self)
            switch self {
            case let .function(tool):
                try fields.encode("function", forKey: .type)
                try fields.encode(tool.name, forKey: .name)
                try fields.encode(tool.description, forKey: .description)
                try fields.encode(true, forKey: .strict)
                try fields.encode(tool.parameters, forKey: .parameters)

            case let .namespace(namespace, tools):
                try fields.encode("namespace", forKey: .type)
                try fields.encode(namespace.name, forKey: .name)
                try fields.encode(namespace.description, forKey: .description)
                try fields.encode(tools, forKey: .tools)
            }
        }

        private enum Keys: String, CodingKey {
            case type
            case name
            case description
            case strict
            case parameters
            case tools
        }
    }

    struct InputItem: Encodable {
        var role: String?
        var content: Content?
        var type: String?
        var callId: String?
        var name: String?
        var arguments: String?
        var namespace: String?
        var output: Content?

        static func items(for message: AgentMessage, namespace: String?) -> [Self] {
            switch message {
            case let .user(message):
                return [Self(role: "user", content: Content(message.content))]

            case let .tool(message):
                return [Self(type: "function_call_output", callId: message.call.id, output: Content(message.content))]

            case let .assistant(response):
                var items = response.text.isEmpty ? [] : [Self(role: "assistant", content: .text(response.text))]
                items += response.toolCalls.map { call in
                    Self(
                        type: "function_call",
                        callId: call.id,
                        name: call.name,
                        arguments: call.argumentsJSON,
                        namespace: namespace,
                    )
                }
                return items
            }
        }

        private enum CodingKeys: String, CodingKey {
            case role
            case content
            case type
            case callId = "call_id"
            case name
            case arguments
            case namespace
            case output
        }
    }

    enum Content: Encodable {
        case text(String)
        case parts([Part])

        init(_ content: [AgentContent]) {
            let texts = content.compactMap(\.textValue)
            self = texts.count == content.count ? .text(texts.joined(separator: "\n")) : .parts(content.map(Part.init))
        }

        func encode(to encoder: any Encoder) throws {
            var value = encoder.singleValueContainer()
            switch self {
            case let .text(text): try value.encode(text)
            case let .parts(parts): try value.encode(parts)
            }
        }

        struct Part: Encodable {
            let type: String
            var text: String?
            var imageURL: String?
            var detail: String?

            init(_ content: AgentContent) {
                switch content {
                case let .text(payload):
                    type = "input_text"
                    text = payload.value

                case let .image(image):
                    type = "input_image"
                    imageURL = "data:\(image.mediaType);base64,\(image.data.base64EncodedString())"
                    detail = "high"
                }
            }

            private enum CodingKeys: String, CodingKey {
                case type
                case text
                case imageURL = "image_url"
                case detail
            }
        }
    }
}

private extension AgentMessage {
    var openAIReplay: Data? {
        guard case let .assistant(response) = self, let replay = response.replay, replay.format == OpenAIReplay.format
        else {
            return nil
        }
        return replay.data
    }
}
