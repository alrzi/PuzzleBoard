import AgentHarnessAPI
import Foundation

struct DefaultAgentSession<Context>: AgentSession {
    enum Model {
        case fixed(any AgentModel)
        case byID(AgentModelResolver)

        func resolve(_ id: String) throws -> any AgentModel {
            switch self {
            case let .fixed(model): model
            case let .byID(resolve): try resolve(id)
            }
        }
    }

    private let model: Model
    private let tools: any AgentTools<Context>
    private let instructions: String
    private let retainImagesInHistory: Bool
    private let maxRounds: Int
    private var history: [AgentMessage] = []

    init(
        model: Model,
        tools: any AgentTools<Context>,
        instructions: String,
        maxRounds: Int,
        retainImagesInHistory: Bool,
        initialHistory: [AgentMessage],
    ) {
        self.model = model
        self.tools = tools
        self.maxRounds = maxRounds
        self.instructions = instructions
        self.retainImagesInHistory = retainImagesInHistory
        remember(initialHistory)
    }

    mutating func run(
        _ content: [AgentContent],
        modelID: String,
        context: Context,
    ) async throws(AgentRunError) -> AgentRunResult {
        var didCommit = false
        var lastCompleteRound: [AgentMessage]?

        do {
            try Task.checkCancellation()
            let activeModel = try model.resolve(modelID)
            let definitions = try tools.definitions()
            var messages = history + [.user(.init(content: content))]

            for _ in 0..<max(0, maxRounds) {
                try Task.checkCancellation()
                let request = AgentModelRequest(
                    modelID: modelID,
                    instructions: instructions,
                    messages: messages,
                    tools: definitions,
                )
                let response = try await activeModel.respond(to: request)
                try Task.checkCancellation()
                messages.append(.assistant(response))

                if response.toolCalls.isEmpty {
                    let isEmpty = response.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    if didCommit, response.refused || isEmpty {
                        break
                    }
                    remember(messages)
                    return .reply(.init(text: response.text, didCommit: didCommit))
                }

                for call in response.toolCalls {
                    try Task.checkCancellation()
                    let result = try await tools.execute(call, in: context)
                    didCommit = didCommit || result.didCommit
                    messages.append(.tool(.init(call: call, content: result.content)))
                }
                if didCommit {
                    lastCompleteRound = messages
                }
            }
            throw AgentRunError.roundLimitReached
        }
        catch {
            if Task.isCancelled {
                throw .underlying(CancellationError())
            }
            let failure = error as? AgentRunError ?? .underlying(error)
            if case .underlying(is CancellationError) = failure {
                throw failure
            }
            guard didCommit else {
                throw failure
            }
            if let lastCompleteRound {
                remember(lastCompleteRound)
            }
            return .committedWithoutReply
        }
    }
}

private extension DefaultAgentSession {
    mutating func remember(_ messages: [AgentMessage]) {
        if retainImagesInHistory {
            history = messages
        }
        else {
            let turn = messages.dropFirst(history.count)
            history.append(contentsOf: turn.map(\.withoutImages))
        }
    }
}

private extension AgentMessage {
    var withoutImages: Self {
        switch self {
        case var .user(message):
            message.content.removeAll { $0.textValue == nil }
            return .user(message)

        case var .tool(message):
            message.content.removeAll { $0.textValue == nil }
            return .tool(message)

        case .assistant:
            return self
        }
    }
}
