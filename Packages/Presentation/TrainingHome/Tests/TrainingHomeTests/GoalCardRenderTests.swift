// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import Domain
import SwiftUI
import Testing
@testable import TrainingHome

@Suite("Daily goal card layout")
struct GoalCardRenderTests {
    @Test(arguments: [CGFloat(288), 343, 370, 398])
    func `reaching and exceeding the goal keeps the card size stable`(width: CGFloat) async throws {
        // Given
        let goal = DailyTraining.goal
        var heights: Set<Int> = []
        for count in [0, goal / 2, goal, goal + 1] {
            let ids = Set<Puzzle.ID>((0..<count).map { "puzzle-\($0)" })
            let dashboard = TrainingDashboardLoader(
                puzzleCatalog: StubPuzzleCatalog(available: [.chess: ids]),
                progress: StubTrainingOverview(today: [.chess: ids]),
            )
            let week = try await dashboard.load(on: .now, calendar: .current, knownTotals: [:]).week

            // When
            let renderer = ImageRenderer(content: DailyProgressView(week: week))
            renderer.proposedSize = ProposedViewSize(width: width, height: nil)
            let image = try #require(renderer.cgImage)
            heights.insert(image.height)

            // Then
            #expect(week.todayCount == count)
            #expect(image.width == Int(width))
        }
        #expect(heights.count == 1)
    }
}
