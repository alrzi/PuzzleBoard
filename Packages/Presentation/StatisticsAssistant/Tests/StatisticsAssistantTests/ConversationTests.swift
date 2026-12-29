// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
@testable import BoardUI
import Domain
import Foundation
import ReportCharts
@testable import StatisticsAssistant
import SwiftUI
import Testing
import UIKit

@Suite("Statistics chat")
struct ConversationTests {
    @Test
    func `an invalid reply reports one decoding error without the question`() async {
        // Given
        let logger = TestLogger()
        let agent = StubStatisticsAgent()
        await agent.invalidateReport()
        let chat = StatisticsConversation(
            logger: logger,
            agent: agent,
            report: StatisticsReportModel(),
            replyCatalogResult: Result { try ReplyCatalog() },
        )

        // When
        await #expect(throws: (any Error).self) {
            _ = try await chat.reply(to: "private question")
        }

        // Then
        #expect(logger.entries.map(\.event.description) == ["reply_decode_failed"])
        #expect(logger.entries.first?.traceID != nil)
        #expect(logger.entries.first?.parameters.isEmpty == true)
    }

    @Test
    func `history keeps only the latest eight sources`() throws {
        // Given
        let catalog = try ReplyCatalog()
        let report = StatisticsReportModel()
        var chat = StatisticsConversation(
            logger: TestLogger(),
            agent: StubStatisticsAgent(),
            report: report,
            replyCatalogResult: .success(catalog),
        )

        // When
        for index in 0..<12 {
            chat.submit(String(index))
            let message = try #require(chat.pending.first)
            #expect(report.activeID == message.id)
            let json = #"{"version":1,"root":{"type":"text","props":{"value":"\#(index)"}}}"#
            try chat.complete(message.id, with: catalog.decode(Data(json.utf8)))
        }

        // Then
        #expect(chat.messages.compactMap(\.reply).count == 12)
        #expect(report.activeID == nil)
        #expect(report.messages.count == 12)
        #expect(chat.history.map(\.question) == (4..<12).map(String.init))

        // When
        chat.clear()

        // Then
        #expect(chat.history.isEmpty)
    }

    @Test(arguments: [true, false])
    func `chat opens with an empty composer after sign in or session restoration`(restored: Bool) async throws {
        // Given
        let agent = StubStatisticsAgent()
        if restored {
            try await agent.signIn(openBrowser: { _ in }, onCallbackAccepted: {})
        }
        let model = StatisticsAssistantFactory(
            logger: TestLogger(),
            agent: agent,
            trainingManager: StubTraining(),
            runs: StubTraining(),
            subviewsFactory: StatisticsAssistantSubviewsFactory { QuestionComposerModel(dictation: StubDictation()) },
        ).viewModel(initialInput: nil)

        // When
        await model.workStarted()
        if !restored {
            guard case .signedOut = model.state else {
                Issue.record("Expected the sign-in invitation")
                return
            }
            model.signInTapped()
            await model.workStarted()
        }
        await model.reportStarted()

        // Then
        guard case .review = model.state else {
            Issue.record("Expected the chat welcome screen")
            return
        }
        #expect(model.conversation.messages.isEmpty)
        #expect(model.composer.question.isEmpty)
        #expect(await agent.questions.isEmpty)

        // When
        model.composer.suggestionTapped("Compare weeks")
        model.composer.sendTapped(onSubmitted: model.questionSubmitted)
        await model.reportStarted()
        await model.reportStarted()

        // Then
        #expect(await agent.questions == ["Compare weeks"])
        #expect(model.conversation.pending.isEmpty)
    }

    @Test
    func `the chart list renders and a numbered follow up retains the examples`() async throws {
        // Given
        let agent = StubStatisticsAgent()
        var conversation = makeConversation(agent: agent)
        let question = "Какие графики ты можешь показать?"
        await agent.respond(with: """
        {"version":1,"root":{"type":"capabilities","props":{"examples":[
          {"chart":"columns","question":"Какими фигурами я чаще ошибаюсь?"},
          {"chart":"line","question":"Как менялась точность за неделю?"},
          {"chart":"donut","question":"Какую долю задач я решил без подсказок?"}
        ]}}}
        """)

        // When
        conversation.submit(question)
        let request = try #require(conversation.pending.first)
        let reply = try await conversation.reply(to: request.question)

        // Then
        let document = reply.document
        guard case let .capabilities(list) = document.root.component
        else {
            Issue.record("Expected a capability list")
            return
        }
        let format = try #require(await agent.formats.first)
        #expect(Set(format.charts) == Set(AnswerChart.Kind.allCases.map(\.rawValue)))
        #expect(format.componentGuide.contains("capabilities"))
        #expect(format.componentGuide.contains(#""bars""#))
        #expect(list.examples.map(\.chart) == [.columns, .line, .donut])

        // When
        let renderer = ImageRenderer(content: DocumentView(document: document, actions: nil))
        renderer.proposedSize = ProposedViewSize(width: 250, height: nil)

        // Then
        #expect(renderer.cgImage != nil)

        // When
        conversation.complete(request.id, with: reply)

        // Then
        #expect(conversation.messages.first?.id == request.id)

        // When
        await agent.respond(with: chart)
        conversation.submit("Покажи первый")
        let next = try #require(conversation.pending.first)
        _ = try await conversation.reply(to: next.question)

        // Then
        #expect(await agent.contexts.last?.first?.answer.contains(list.examples[0].question) == true)
        let nextFormat = try #require(await agent.formats.last)
        #expect(nextFormat.charts.suffix(3) == ["columns", "line", "donut"])
    }

    @Test
    func `opening the text chat does not activate dictation`() async {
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

        // When
        model.signInTapped()
        await model.workStarted()
        model.composer.suggestionTapped("Compare weeks")
        model.composer.sendTapped(onSubmitted: model.questionSubmitted)
        await model.reportStarted()

        // Then
        #expect(dictation.starts == 0)
        #expect(model.conversation.history.first?.question == "Compare weeks")
    }

    @Test
    func `the next question sees the previous chart and sign out clears both turns`() async throws {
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
        model.composer.suggestionTapped("Когда я лучше решаю?")
        await agent.respond(with: chart)
        model.composer.sendTapped(onSubmitted: model.questionSubmitted)
        await model.reportStarted()
        let first = try #require(model.conversation.messages.first)

        // When
        model.composer.question = "А по шахматам?"
        model.composer.sendTapped(onSubmitted: model.questionSubmitted)
        await model.reportStarted()

        // Then
        let history = try #require(await agent.contexts.last)
        #expect(history.count == 1)
        #expect(history.first?.question == "Когда я лучше решаю?")
        #expect(history.first?.answer.contains("18:00") == true)
        #expect(model.conversation.messages.count == 2)
        #expect(model.conversation.messages.first?.id == first.id)
        #expect(model.composer.question.isEmpty)
        model.signOutTapped()
        await model.workStarted()
        #expect(model.conversation.messages.isEmpty)
    }

    @Test
    func `failed turns keep the draft and stay out of context`() async {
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
        model.composer.recordTapped()
        await model.composer.workStarted(onSubmitted: model.questionSubmitted)
        model.composer.stopTapped()
        await model.reportStarted()
        model.composer.question = "And this week?"
        await agent.invalidateReport()

        // When
        model.composer.sendTapped(onSubmitted: model.questionSubmitted)
        await model.reportStarted()

        // Then
        #expect(model.conversation.messages.count == 1)
        #expect(model.composer.question == "And this week?")
        await agent.respond(with: chart)
        model.composer.sendTapped(onSubmitted: model.questionSubmitted)
        await model.reportStarted()
        #expect(await agent.contexts.last?.count == 1)
        #expect(model.conversation.messages.count == 2)
    }

    @Test
    func `voice follow ups wait for the preceding answer and preserve the next draft`() async {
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
        model.composer.question = "Chess"
        model.composer.sendTapped(onSubmitted: model.questionSubmitted)

        // When
        model.composer.recordTapped()
        await model.composer.workStarted(onSubmitted: model.questionSubmitted)
        model.composer.stopTapped()
        #expect(model.conversation.pending.map(\.question) == ["Chess", "Best hour"])
        let queuedIDs = model.conversation.messages.map(\.id)
        model.composer.question = "And on weekends?"
        await model.reportStarted()
        #expect(model.conversation.messages.map(\.id) == queuedIDs)
        #expect(model.conversation.messages.first?.reply != nil)
        #expect(model.conversation.pending.first?.id == queuedIDs.last)
        await model.reportStarted()

        // Then
        #expect(await agent.questions == ["Chess", "Best hour"])
        #expect(model.conversation.messages.map(\.id) == queuedIDs)
        #expect(await agent.contexts.last?.first?.question == "Chess")
        #expect(model.composer.question == "And on weekends?")
        #expect(model.conversation.pending.isEmpty)
    }

    @Test
    func `a late reply cannot replace an identical question sent after cancellation`() async throws {
        // Given
        var conversation = makeConversation(agent: StubStatisticsAgent())
        conversation.submit("Best time?")
        let original = try #require(conversation.pending.first)
        let lateReply = try await conversation.reply(to: original.question)
        conversation.submit(original.question)
        let next = try #require(conversation.pending.last)

        // When
        conversation.removePending()
        conversation.complete(original.id, with: lateReply)

        // Then
        #expect(original.id != next.id)
        #expect(conversation.messages.count == 1)
        #expect(conversation.pending.first?.id == next.id)
        #expect(conversation.messages.first?.reply == nil)
    }

    @Test
    func `stopping an answer preserves the new draft`() async {
        // Given
        let model = StatisticsAssistantViewModel(
            logger: TestLogger(),
            agent: StubStatisticsAgent(),
            initialInput: nil,
            practice: nil,
            replyCatalogResult: Result { try ReplyCatalog() },
            subviewsFactory: StatisticsAssistantSubviewsFactory { QuestionComposerModel(dictation: StubDictation()) },
        )
        model.signInTapped()
        await model.workStarted()
        model.composer.question = "Best time?"
        model.composer.sendTapped(onSubmitted: model.questionSubmitted)
        model.composer.question = "New question"

        // When
        model.cancelReportTapped()

        // Then
        #expect(model.conversation.pending.isEmpty)
        #expect(model.composer.question == "New question")
    }

    @Test(arguments: [320, 390])
    func `the composer stays compact while waiting for an answer`(_ width: Int) {
        // Given
        let model = QuestionComposerModel(dictation: StubDictation())
        let available = CGFloat(width - 40)
        let host = UIHostingController(rootView: ComposerLayout(model: model).dynamicTypeSize(.large))

        // When
        let size = host.sizeThatFits(in: CGSize(width: available, height: 500))

        // Then
        #expect(size.width <= available + 1)
        #expect(size.height >= 44)
        #expect(size.height < 80)
    }

    @Test
    func `the chat offers both column and bar charts and preserves the requested format`() throws {
        // Given
        let catalog = try ComponentCatalog<ReplyComponent>(
            elements: [CompactAnswer.self],
            modifiers: [],
            actions: [],
            flags: [],
        )
        let schema = try #require(String(data: catalog.jsonSchema(), encoding: .utf8))

        // When
        let report = try catalog.decode(Data(chart.utf8))
        guard case let .answer(answer) = report.root.component else {
            Issue.record("Missing typed answer")
            return
        }

        // Then
        #expect(schema.contains(#""columns""#))
        #expect(schema.contains(#""bars""#))
        guard case let .columns(columns) = answer.chart else {
            Issue.record("Expected a column chart")
            return
        }
        #expect(columns.values.map(\.value) == [60, 70, 85])
    }

    @Test(arguments: [320, 390])
    func `a chart reply fits in the chat on small phones`(_ width: Int) throws {
        // Given
        let catalog = try ComponentCatalog<ReplyComponent>(
            elements: [CompactAnswer.self],
            modifiers: [],
            actions: [],
            flags: [],
        )
        let document = try catalog.decode(Data(chart.utf8))

        // When
        let renderer = ImageRenderer(content: DocumentView(document: document, actions: nil).padding(16))
        renderer.proposedSize = ProposedViewSize(width: CGFloat(width - 44), height: nil)
        let image = try #require(renderer.cgImage)

        // Then
        #expect(document.issues.isEmpty)
        #expect(image.height > 200)
        #expect(image.height <= 450)
    }

    private var chart: String {
        """
        {"version":1,"root":{"type":"answer","props":{
          "headline":"Лучший час — с 18:00 до 19:00",
          "detail":"За месяц самостоятельно решено 17 из 20 задач (85 %).",
          "chart":{"kind":"columns","title":"Без подсказок, %","values":[
            {"label":"09:00","value":60},{"label":"14:00","value":70},{"label":"18:00","value":85}
          ]}
        }}}
        """
    }

    @Test(arguments: DynamicTypeSize.allCases, [true, false])
    func `a long question leaves room for the conversation`(size: DynamicTypeSize, landscape: Bool) {
        // Given
        let model = QuestionComposerModel(dictation: StubDictation())
        model.question = String(repeating: "How can I improve my tactics? ", count: 10)
        let input = ComposerLayout(model: model)
            .environment(\.verticalSizeClass, landscape ? .compact : .regular)
            .dynamicTypeSize(size)
        let width: CGFloat = landscape ? 540 : 280

        // When
        let bounds = UIHostingController(rootView: input).sizeThatFits(in: CGSize(width: width, height: 600))

        // Then
        #expect(bounds.width <= width + 1)
        #expect(bounds.height >= 44)
        #expect(bounds.height < (landscape ? 110 : 220))
    }
}

private struct ComposerLayout: View {
    @FocusState private var focused: Bool
    let model: QuestionComposerModel

    var body: some View {
        QuestionComposerView(
            model: model,
            questionFocus: $focused,
            onCancelReportTapped: {},
        ) { _ in }
    }
}
