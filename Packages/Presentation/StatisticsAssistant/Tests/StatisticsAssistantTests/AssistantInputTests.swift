// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import BoardUI
import Domain
@testable import StatisticsAssistant
import Testing

@Suite("Chat input")
struct AssistantInputTests {
    @Test(arguments: [ChatInput.keyboard, .voice, nil], [true, false])
    func `chat activates the requested input only once after authentication`(
        input: ChatInput?,
        restored: Bool,
    ) async throws {
        // Given
        let agent = StubStatisticsAgent()
        if restored {
            try await agent.signIn(openBrowser: { _ in }, onCallbackAccepted: {})
        }
        let voice = StubDictation()
        let model = StatisticsAssistantFactory(
            logger: TestLogger(),
            agent: agent,
            trainingManager: StubTraining(),
            runs: StubTraining(),
            subviewsFactory: StatisticsAssistantSubviewsFactory { QuestionComposerModel(dictation: voice) },
        ).viewModel(initialInput: input)
        var focusRequests = 0

        // When
        await model.workStarted()
        if !restored {
            model.composerAppeared { focusRequests += 1 }
            #expect(focusRequests == 0)
            #expect(model.composer.isEditing)
            model.signInTapped()
            await model.workStarted()
        }
        model.composerAppeared { focusRequests += 1 }
        await model.composer.workStarted(onSubmitted: model.questionSubmitted)
        model.composer.cancelTapped()
        model.composerAppeared { focusRequests += 1 }

        // Then
        #expect(focusRequests == (input == .keyboard ? 1 : 0))
        #expect(voice.starts == (input == .voice ? 1 : 0))
        #expect(model.composer.isEditing)
        #expect(await agent.questions.isEmpty)
    }

    @Test(arguments: [true, false])
    func `a submitted question is sent exactly once in chat`(spoken: Bool) async throws {
        // Given
        let agent = StubStatisticsAgent()
        try await agent.signIn(openBrowser: { _ in }, onCallbackAccepted: {})
        let voice = StubDictation()
        let factory = StatisticsAssistantFactory(
            logger: TestLogger(),
            agent: agent,
            trainingManager: StubTraining(),
            runs: StubTraining(),
            subviewsFactory: StatisticsAssistantSubviewsFactory { QuestionComposerModel(dictation: voice) },
        )
        let model = factory.viewModel(initialInput: nil)
        await model.workStarted()
        let composer = model.composer

        // When
        if spoken {
            composer.recordTapped()
            await composer.workStarted(onSubmitted: model.questionSubmitted)
            composer.stopTapped()
        }
        else {
            composer.question = "  Best hour  "
            composer.sendTapped(onSubmitted: model.questionSubmitted)
        }
        #expect(await agent.questions.isEmpty)
        #expect(model.composer.question.isEmpty)
        #expect(model.conversation.pending.first?.question == "Best hour")
        await model.reportStarted()
        await model.reportStarted()

        // Then
        #expect(await agent.questions == ["Best hour"])
        #expect(model.conversation.messages.count == 1)
        #expect(composer.question.isEmpty)
    }
}
