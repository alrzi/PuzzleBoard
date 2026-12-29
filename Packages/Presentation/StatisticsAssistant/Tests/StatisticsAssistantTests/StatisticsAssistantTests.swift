// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import BoardUI
import Domain
import Foundation
@testable import StatisticsAssistant
import Testing

@Suite("Voice questions about training")
struct StatisticsAssistantTests {
    @Test(arguments: [StatisticsAgentError.authenticationRequired, .accessUnavailable, .invalidReport])
    func `only an expired session clears the conversation when sign out fails`(error: StatisticsAgentError) async {
        // Given
        let agent = StubStatisticsAgent()
        let model = StatisticsAssistantViewModel(
            logger: TestLogger(),
            agent: agent,
            initialInput: nil,
            practice: nil,
            replyCatalogResult: Result { try ReplyCatalog() },
            subviewsFactory: StatisticsAssistantSubviewsFactory { QuestionComposerModel(dictation: StubDictation()) },
        )
        model.signInTapped()
        await model.workStarted()
        model.questionSubmitted("Compare weeks")
        await model.reportStarted()
        #expect(model.conversation.messages.count == 1)
        await agent.failSignOut(with: error)

        // When
        model.signOutTapped()
        await model.workStarted()

        // Then
        switch (error, model.state) {
        case (.authenticationRequired, .signedOut(.some)):
            #expect(model.conversation.messages.isEmpty)

        case (.accessUnavailable, .signedOut(.some)), (.invalidReport, .review(.some)):
            #expect(model.conversation.messages.count == 1)

        default:
            Issue.record("Unexpected account state after sign-out failure")
        }
    }

    @Test
    func `sign in keeps the microphone off and finishing dictation submits once`() async {
        // Given
        let agent = StubStatisticsAgent()
        let dictation = StubDictation()
        let model = StatisticsAssistantViewModel(
            logger: TestLogger(),
            agent: agent,
            initialInput: nil,
            practice: nil,
            replyCatalogResult: Result { try ReplyCatalog() },
            subviewsFactory: StatisticsAssistantSubviewsFactory { QuestionComposerModel(dictation: dictation) },
        )
        await model.workStarted()
        #expect(dictation.starts == 0)
        guard case .signedOut = model.state else {
            Issue.record("Expected a sign-in invitation")
            return
        }

        // When
        model.signInTapped()
        await model.workStarted()
        #expect(dictation.starts == 0)
        model.composer.recordTapped()
        await model.composer.workStarted(onSubmitted: model.questionSubmitted)
        #expect(dictation.starts == 1)
        model.composer.stopTapped()
        #expect(model.conversation.pending.map(\.question) == ["Best hour"])
        await model.reportStarted()

        // Then
        #expect(await agent.questions == ["Best hour"])
        #expect(model.conversation.messages.count == 1)
        guard let document = model.conversation.messages.first?.reply else {
            Issue.record("Missing report")
            return
        }
        #expect(document.issues.isEmpty)
        #expect(model.composer.question.isEmpty)
    }

    @Test
    func `a restored account can type after denying the microphone and sign out`() async throws {
        // Given
        let agent = StubStatisticsAgent()
        try await agent.signIn(openBrowser: { _ in }, onCallbackAccepted: {})
        let dictation = StubDictation()
        dictation.denied = true
        let model = StatisticsAssistantViewModel(
            logger: TestLogger(),
            agent: agent,
            initialInput: nil,
            practice: nil,
            replyCatalogResult: Result { try ReplyCatalog() },
            subviewsFactory: StatisticsAssistantSubviewsFactory { QuestionComposerModel(dictation: dictation) },
        )

        // When
        await model.workStarted()
        #expect(dictation.starts == 0)
        #expect(model.composer.isEditing)
        model.composer.recordTapped()
        await model.composer.workStarted(onSubmitted: model.questionSubmitted)
        guard case .editing(.some) = model.composer.state else {
            Issue.record("Expected editable fallback")
            return
        }
        model.composer.question = "   "
        model.composer.sendTapped(onSubmitted: model.questionSubmitted)
        #expect(model.state.work == nil)
        model.composer.question = "Chess?"
        #expect(model.composer.canSend)
        model.signOutTapped()
        await model.workStarted()

        // Then
        #expect(model.composer.question.isEmpty)
        #expect(await agent.questions.isEmpty)
        #expect(await !agent.connected)
    }

    @Test
    func `a malformed report keeps the question editable`() async {
        // Given
        let agent = StubStatisticsAgent()
        await agent.invalidateReport()
        let model = StatisticsAssistantViewModel(
            logger: TestLogger(),
            agent: agent,
            initialInput: nil,
            practice: nil,
            replyCatalogResult: Result { try ReplyCatalog() },
            subviewsFactory: StatisticsAssistantSubviewsFactory { QuestionComposerModel(dictation: StubDictation()) },
        )
        model.signInTapped()
        await model.workStarted()
        model.composer.recordTapped()
        await model.composer.workStarted(onSubmitted: model.questionSubmitted)
        model.composer.stopTapped()

        // When
        await model.reportStarted()

        // Then
        #expect(model.composer.question == "Best hour")
        guard case .review(.some) = model.state else {
            Issue.record("Expected a recoverable error")
            return
        }
    }

    @Test
    func `closing the login browser cancels sign in without recording`() async {
        // Given
        let agent = StubStatisticsAgent()
        await agent.waitForLogin()
        let dictation = StubDictation()
        let model = StatisticsAssistantViewModel(
            logger: TestLogger(),
            agent: agent,
            initialInput: nil,
            practice: nil,
            replyCatalogResult: Result { try ReplyCatalog() },
            subviewsFactory: StatisticsAssistantSubviewsFactory { QuestionComposerModel(dictation: dictation) },
        )
        model.signInTapped()
        let task = Task { await model.workStarted() }
        defer { task.cancel() }
        let deadline = ContinuousClock.now + .seconds(2)
        while case .working = model.state, ContinuousClock.now < deadline {
            await Task.yield()
        }
        guard case .browser = model.state else {
            Issue.record("Expected login browser")
            return
        }

        // When
        model.browserDismissed()
        task.cancel()
        await task.value

        // Then
        #expect(dictation.starts == 0)
        #expect(await !agent.connected)
        guard case .signedOut(nil) = model.state else {
            Issue.record("Expected sign-in invitation")
            return
        }
    }

    @Test
    func `leaving during recording stops capture without sending`() async {
        // Given
        let agent = StubStatisticsAgent()
        let dictation = StubDictation()
        let model = StatisticsAssistantViewModel(
            logger: TestLogger(),
            agent: agent,
            initialInput: nil,
            practice: nil,
            replyCatalogResult: Result { try ReplyCatalog() },
            subviewsFactory: StatisticsAssistantSubviewsFactory { QuestionComposerModel(dictation: dictation) },
        )
        model.signInTapped()
        await model.workStarted()
        model.composer.recordTapped()
        await model.composer.workStarted(onSubmitted: model.questionSubmitted)

        dictation.recognize("Partial result")

        // When
        model.composer.cancelTapped()
        dictation.stop()

        // Then
        #expect(model.conversation.pending.isEmpty)
        #expect(dictation.cancelled)
        #expect(await agent.questions.isEmpty)
    }

    @Test
    func `silence never sends a preexisting draft`() async {
        // Given
        let dictation = StubDictation()
        dictation.result = "   "
        let model = StatisticsAssistantViewModel(
            logger: TestLogger(),
            agent: StubStatisticsAgent(),
            initialInput: nil,
            practice: nil,
            replyCatalogResult: Result { try ReplyCatalog() },
            subviewsFactory: StatisticsAssistantSubviewsFactory { QuestionComposerModel(dictation: dictation) },
        )
        model.signInTapped()
        await model.workStarted()
        model.composer.question = "Chess"
        model.composer.recordTapped()
        await model.composer.workStarted(onSubmitted: model.questionSubmitted)

        // When
        model.composer.stopTapped()

        // Then
        #expect(model.composer.isEditing)
        #expect(model.composer.question == "Chess")
        #expect(model.conversation.pending.isEmpty)
    }

    @Test
    func `the final transcript is sent once after partial results`() async {
        // Given
        let dictation = StubDictation()
        let model = StatisticsAssistantViewModel(
            logger: TestLogger(),
            agent: StubStatisticsAgent(),
            initialInput: nil,
            practice: nil,
            replyCatalogResult: Result { try ReplyCatalog() },
            subviewsFactory: StatisticsAssistantSubviewsFactory { QuestionComposerModel(dictation: dictation) },
        )
        model.signInTapped()
        await model.workStarted()
        model.composer.question = "Chess"
        model.composer.recordTapped()
        await model.composer.workStarted(onSubmitted: model.questionSubmitted)
        dictation.recognize("Best")
        #expect(model.conversation.pending.isEmpty)

        // When
        dictation.stop()
        model.composer.stopTapped()

        // Then
        #expect(model.conversation.pending.map(\.question) == ["Chess Best hour"])
        #expect(model.composer.question.isEmpty)
    }
}
