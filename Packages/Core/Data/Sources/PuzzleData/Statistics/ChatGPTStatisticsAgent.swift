// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentHarnessAPI
import AgentHarnessOpenAI
import ChatGPTSignIn
import ChatGPTSignInAPI
import Domain
import Foundation
import LoggingAPI
import NetworkServiceDomain

actor ChatGPTStatisticsAgent: StatisticsAgent {
    private let logger: any Logger
    private let queryExecutor: StatisticsQueryExecutor
    private let client = ChatGPTSignInFactory.make(appName: "Board Puzzles", storageNamespace: "alrzi.PuzzleBoard")
    private let network: any NetworkClientProtocol
    private var modelLookup: Task<String, Error>?

    init(logger: any Logger, queryExecutor: StatisticsQueryExecutor, network: any NetworkClientProtocol) {
        self.logger = logger
        self.network = network
        self.queryExecutor = queryExecutor
    }

    func restore() async throws -> Bool {
        do {
            guard try await client.restore() != nil else {
                resetModel()
                return false
            }
            prepareModel()
            return true
        }
        catch let error as ChatGPTSignInError {
            resetModel()
            switch error {
            case .sessionExpired, .invalidIdentity, .requestFailed(status: 401): return false
            default: throw error
            }
        }
    }

    func signIn(openBrowser: OpenBrowser, onCallbackAccepted: CloseBrowser) async throws {
        do {
            resetModel()
            _ = try await client.signIn(openBrowser: openBrowser, onCallbackAccepted: onCallbackAccepted)
            prepareModel()
        }
        catch ChatGPTSignInError.planUnavailable {
            throw StatisticsAgentError.accessUnavailable
        }
    }

    func signOut() async throws {
        resetModel()
        try await client.signOut()
    }

    func report(_ request: StatisticsRequest) async throws -> StatisticsResponse {
        do {
            return try await generateReport(request)
        }
        catch {
            if !Task.isCancelled, !(error is CancellationError), !(error is LoggedError) {
                logger.error(ReportLogEvent.failure(error))
            }
            throw error
        }
    }

    private func generateReport(_ request: StatisticsRequest) async throws -> StatisticsResponse {
        do {
            let lookup = prepareModel()
            let modelSlug = try await lookup.value
            try Task.checkCancellation()
            let model = AgentHarnessFactory.makeOpenAIModel(namespace: nil, withResponseStream: withStream)
            let runner = StatisticsReportRunner(
                queryExecutor: queryExecutor,
                model: model,
                prompt: StatisticsPrompt(timeZone: .current),
            )
            return try await runner.run(request, modelSlug: modelSlug)
        }
        catch {
            let cause: any Error = if case let AgentRunError.underlying(underlying) = error {
                underlying
            }
            else {
                error
            }
            if !Task.isCancelled {
                resetModel()
            }
            if case ChatGPTSignInError.sessionExpired = cause {
                throw StatisticsAgentError.authenticationRequired
            }
            if let networkError = cause as? NetworkError {
                switch networkError {
                case .unauthorized, .serverError(statusCode: 401): throw StatisticsAgentError.authenticationRequired
                case .serverError(statusCode: 403): throw StatisticsAgentError.accessUnavailable
                case let .networkUnavailable(code): throw URLError(code)
                default: throw URLError(.badServerResponse)
                }
            }
            throw cause
        }
    }

    @discardableResult
    private func prepareModel() -> Task<String, Error> {
        if let modelLookup {
            return modelLookup
        }
        let lookup = Task { try await availableModel() }
        modelLookup = lookup
        return lookup
    }

    private func resetModel() {
        modelLookup?.cancel()
        modelLookup = nil
    }

    private func availableModel() async throws -> String {
        let request = try await ChatGPTModelsRequest(accessToken: client.accessToken())
        let availableModels = try await network.perform(request)
        guard let model = availableModels.models.first(where: { $0.visibility == "list" }) else {
            throw StatisticsAgentError.accessUnavailable
        }
        return model.slug
    }

    private nonisolated func withStream(
        body: Data,
        read: (URLSession.AsyncBytes) async throws -> AgentModelResponse,
    ) async throws -> AgentModelResponse {
        let request = try await responseRequest(body: body)
        let (bytes, _) = try await network.bytes(for: request)
        defer { bytes.task.cancel() }
        return try await read(bytes)
    }

    private func responseRequest(body: Data) async throws -> ChatGPTResponsesRequest {
        try await ChatGPTResponsesRequest(accessToken: client.accessToken(), body: body)
    }
}
