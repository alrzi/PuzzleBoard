// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import Domain
import Foundation
@testable import PuzzleBoard
@testable import PuzzleData
@testable import PuzzlePractice
@testable import ReportCharts
@testable import StatisticsAssistant
import SwiftUI
import Testing
import UIKit

extension AppFlowTests {
    @Test
    func `chat opens a series once and resumes it from the same conversation`() throws {
        // Given
        let flow = try makeAppearanceFlow()
        flow.navigation?.path.removeLast()
        flow.homeChatTapped()
        guard case let .assistant(chat) = flow.currentRouteModel else {
            Issue.record("Expected chat")
            return
        }
        let series = try #require(TrainingSeries(
            discipline: .russian,
            themes: [.capture],
            length: 15,
            difficulty: .harder,
        ))
        let chatID = ObjectIdentifier(chat)

        // When
        flow.assistantPracticeTapped(series, from: chatID)
        flow.assistantPracticeTapped(series, from: chatID)
        let practice = try activePractice(in: flow)

        // Then
        #expect(practice.run?.series == series)
        #expect(flow.navigation?.path == [.assistant, .practice(.russian)])
        flow.navigation?.path.removeLast()
        flow.assistantPracticeTapped(series, from: chatID)
        #expect(try activePractice(in: flow) === practice)
    }

    @Test(arguments: [false, true])
    func `a chat recommendation resumes the same puzzle or replaces the series only after confirmation`(
        replace: Bool,
    ) async throws {
        // Given
        let agent = StubStatisticsAgent()
        await agent.respond(with: """
        {"version":1,"root":{"type":"practiceCard","props":{
        "title":"Fork practice","subtitle":"Chess","lengthLabel":"Length",
        "discipline":"chess","theme":"fork","difficulty":"standard","targetLabel":"Goal",
        "targetPercent":80,"stepsLabel":"Steps","steps":["Find two targets"]}}}
        """)
        let storage = try TrainingProgress.inMemory()
        let catalog = try makePuzzleCatalog()
        let progress = PracticeProgressSpy(storage: storage, failure: nil)
        let flow = makeFlow(
            plan: DefaultTrainingPlan(puzzleCatalog: catalog, progress: storage),
            puzzleCatalog: catalog,
            progress: storage,
            practiceProgress: progress,
            agent: agent,
        )
        flow.navigation?.path.removeLast()
        flow.homeChatTapped()
        guard case let .assistant(chat) = flow.currentRouteModel else {
            Issue.record("Expected an assistant route")
            return
        }
        let scene = try #require(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.rootViewController = UIHostingController(rootView: AppFlowContainer(flow: flow))
        window.isHidden = false
        defer { window.isHidden = true }
        try await waitUntil("Chat ready") {
            if case .review = chat.state {
                return true
            }
            return false
        }
        let question = "How can I train forks?"
        chat.questionSubmitted(question)
        try await waitUntil("Agent reply decoded") { chat.report.messages.first?.reply != nil }
        let message = try #require(chat.report.messages.first)
        guard case let .chart(.practice(card)) = message.reply?.root.component else {
            Issue.record("Expected a decoded practice card")
            return
        }
        let controls = try #require(card.controls)
        let lengths = try await controls.availability.lengths(for: card.exercise)
        var choice = PracticeChoice()

        // When
        choice.select(5, from: lengths)
        let length = try #require(choice.length(in: lengths))
        let series = try #require(card.exercise.series(length: length))
        controls.start(series, choice: &choice)
        try await waitUntil("Practice opened") { flow.navigation?.path.count == 2 }
        let first = try activePractice(in: flow)
        try await waitUntil("First puzzle ready") { first.acceptsMoves }
        let board = try board(in: first)

        // Then
        #expect(flow.navigation?.path == [.assistant, .practice(.chess)])
        #expect(first.run?.series == series)
        #expect(series.length == 5)
        #expect(series.difficulty == .standard)
        #expect(board.puzzle.discipline == .chess)
        #expect(board.puzzle.theme == .fork)
        #expect(chat.report.selectedSeries == nil)

        // When
        flow.navigation?.path.removeLast()
        try await waitUntil("Practice dismissed") {
            if case .exited = progress.events.last?.action {
                return true
            }
            return false
        }
        guard case let .assistant(returned) = flow.currentRouteModel else {
            Issue.record("Expected the conversation after closing practice")
            return
        }
        #expect(returned === chat)
        choice.select(10, from: lengths)
        let otherLength = try #require(choice.length(in: lengths))
        let other = try #require(card.exercise.series(length: otherLength))
        controls.start(other, choice: &choice)

        // Then
        #expect(chat.report.messages.map(\.id) == [message.id])
        #expect(chat.report.messages.first?.question == question)
        #expect(choice.replacement == other)
        #expect(chat.report.selectedSeries == nil)
        #expect(flow.navigation?.path == [.assistant])

        // When
        if replace {
            controls.confirmReplacement(&choice)
            controls.confirmReplacement(&choice)
        }
        else {
            choice.cancelReplacement()
            #expect(chat.report.selectedSeries == nil)
            #expect(controls.availability.run(in: .chess)?.id == first.run?.id)
            controls.start(series, choice: &choice)
        }
        try await waitUntil("Practice reopened") { flow.navigation?.path.count == 2 }
        let next = try activePractice(in: flow)
        try await waitUntil("Next puzzle ready") { next.acceptsMoves }

        // Then
        #expect(choice.replacement == nil)
        #expect(flow.navigation?.path == [.assistant, .practice(.chess)])
        #expect(next.run?.series == (replace ? other : series))
        #expect((next === first) == !replace)
        #expect(try (self.board(in: next) === board) == !replace)
    }
}
