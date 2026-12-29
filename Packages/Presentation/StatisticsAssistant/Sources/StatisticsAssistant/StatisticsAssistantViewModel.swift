// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import Domain
import Foundation
import LoggingAPI
import Observation
import ReportCharts

@Observable
public final class StatisticsAssistantViewModel {
    private var initialInput: ChatInput?
    private let agent: any StatisticsAgent
    let composer: QuestionComposerModel
    let report: StatisticsReportModel
    private(set) var state = State.working(.restore)
    private(set) var conversation: StatisticsConversation

    init(
        logger: any Logger,
        agent: any StatisticsAgent,
        initialInput: ChatInput?,
        practice: PracticeAvailability?,
        replyCatalogResult: Result<ReplyCatalog, any Error>,
        subviewsFactory: StatisticsAssistantSubviewsFactory,
    ) {
        self.agent = agent
        self.initialInput = initialInput
        let reportModel = subviewsFactory.makeStatisticsReportModel()
        report = reportModel
        composer = subviewsFactory.makeQuestionComposerModel()
        let controls = practice.map { availability in
            PracticeControls(availability: availability) { [weak reportModel] series in
                reportModel?.selectedSeries = series
            }
        }
        conversation = StatisticsConversation(
            logger: logger,
            agent: agent,
            report: reportModel,
            replyCatalogResult: replyCatalogResult.map { catalog in
                var replyCatalog = catalog
                replyCatalog.practiceControls = controls
                return replyCatalog
            },
        )
    }

    func composerAppeared(focusKeyboard: () -> Void) {
        guard case .review = state, let input = initialInput else {
            return
        }
        initialInput = nil
        switch input {
        case .keyboard: focusKeyboard()
        case .voice: composer.recordTapped()
        }
    }

    func questionSubmitted(_ question: String) {
        guard case .review = state else {
            return
        }
        conversation.submit(question)
        state = .review(nil)
    }

    func workStarted() async {
        guard let work = state.work else {
            return
        }
        do {
            let next = try await perform(work)
            if !Task.isCancelled, state.work == work {
                state = next
            }
        }
        catch {
            if !Task.isCancelled, state.work == work {
                let failure = work.failure(for: error)
                if failure.clearsConversation {
                    conversation.clear()
                }
                state = failure.state
            }
        }
    }

    func signInTapped() {
        state = .working(.signIn)
    }

    func browserDismissed() {
        if case .browser = state {
            state = .signedOut(nil)
        }
    }

    func signOutTapped() {
        state = .working(.signOut)
    }

    func cancelReportTapped() {
        guard let request = conversation.pending.first else {
            return
        }
        conversation.removePending()
        composer.restoreIfEmpty(request.question)
    }

    func reportStarted() async {
        guard case .review = state, !Task.isCancelled, let request = conversation.pending.first else {
            return
        }
        do {
            let reply = try await conversation.reply(to: request.question)
            if !Task.isCancelled {
                conversation.complete(request.id, with: reply)
            }
        }
        catch {
            guard !Task.isCancelled, conversation.pending.first?.id == request.id else {
                return
            }
            cancelReportTapped()
            switch error {
            case StatisticsAgentError.authenticationRequired:
                composer.cancelTapped()
                conversation.clear()
                state = .signedOut(.expiredError)

            case StatisticsAgentError.accessUnavailable:
                state = .review(.planError)

            default:
                state = .review(.reportError)
            }
        }
    }

    private func perform(_ work: AccountAction) async throws -> State {
        switch work {
        case .restore:
            return try await agent.restore() ? .review(nil) : .signedOut(nil)

        case .signIn:
            try await agent.signIn(
                openBrowser: { [weak self] url in
                    guard !Task.isCancelled, self?.state.work == .signIn else {
                        return
                    }
                    self?.state = .browser(url)
                },
                onCallbackAccepted: { [weak self] in
                    guard !Task.isCancelled, self?.state.work == .signIn else {
                        return
                    }
                    self?.state = .working(.signIn)
                },
            )
            return .review(nil)

        case .signOut:
            try await agent.signOut()
            conversation.clear()
            composer.question = ""
            return .signedOut(nil)
        }
    }
}

private struct AccountFailure {
    let state: StatisticsAssistantViewModel.State
    let clearsConversation: Bool
}

private extension StatisticsAssistantViewModel.AccountAction {
    func failure(for error: Error) -> AccountFailure {
        switch error {
        case StatisticsAgentError.authenticationRequired:
            AccountFailure(state: .signedOut(.expiredError), clearsConversation: true)

        case StatisticsAgentError.accessUnavailable:
            AccountFailure(state: .signedOut(.planError), clearsConversation: false)

        default:
            switch self {
            case .restore, .signIn: AccountFailure(state: .signedOut(.accountError), clearsConversation: false)
            case .signOut: AccountFailure(state: .review(.accountError), clearsConversation: false)
            }
        }
    }
}
