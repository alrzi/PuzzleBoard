// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import Domain
import Foundation
@testable import PuzzleData
import Testing

@Suite("Playing an adaptive daily set")
struct AdaptivePlaythroughTests {
    private let calendar = Calendar.autoupdatingCurrent

    @Test
    func `the daily goal combines all games and counts a repeated solution only once`() async throws {
        // Given
        let history = try TrainingProgress.inMemory()
        let plan = try DefaultTrainingPlan(puzzleCatalog: testCatalog(), progress: history)
        let progress = PracticeProgressManager(storage: history)
        let date = Date.now
        for index in 0..<(DailyTraining.goal - 1) {
            let puzzle = try #require(try await plan.next(in: index.isMultiple(of: 2) ? .russian : .international))
            try await progress.submit(puzzle, result: .init(outcome: .independent, mistakeCount: 0, date: date))
        }
        let chess = try #require(try await plan.next(in: .chess))

        // When
        let recorded = try await progress.submit(
            chess,
            result: .init(outcome: .independent, mistakeCount: 0, date: date),
        )
        let duplicate = try await progress.submit(
            chess,
            result: .init(outcome: .independent, mistakeCount: 0, date: date),
        )

        // Then
        #expect(recorded)
        #expect(!duplicate)
        #expect(try await progress.solvedCount(on: date, calendar: calendar) == DailyTraining.goal)
    }

    @Test(arguments: [0, 2, 3, 4])
    func `the third mistake makes the next automatic puzzle easier`(mistakes: Int) async throws {
        // Given
        let history = try TrainingProgress.inMemory()
        let plan = try DefaultTrainingPlan(puzzleCatalog: testCatalog(), progress: history)
        let progress = PracticeProgressManager(storage: history)
        let puzzle = try #require(try await plan.next(in: .chess))

        // When
        try await progress.start(puzzle)
        try await progress.submit(puzzle, result: .init(outcome: .independent, mistakeCount: mistakes, date: .now))
        let next = try #require(try await plan.next(in: .chess))

        // Then
        if mistakes >= 3 {
            #expect(next.difficulty < puzzle.difficulty)
            #expect(next.id != "0zPVB")
        }
        else {
            #expect(next.id == "0zPVB")
        }
    }

    @Test(arguments: Discipline.allCases)
    func `the daily set varies themes and difficulty without repeats`(discipline: Discipline) async throws {
        // Given
        let history = try TrainingProgress.inMemory()
        let date = Date.now
        let catalog = try testCatalog()
        let plan = DefaultTrainingPlan(puzzleCatalog: catalog, progress: history)
        var puzzles: [Puzzle] = []

        // When
        for _ in 0..<DailyTraining.goal {
            let puzzle = try #require(try await plan.next(in: discipline))
            try await history.record(puzzle, result: .init(outcome: .independent, mistakeCount: 0, date: date))
            puzzles.append(puzzle)
        }

        // Then
        #expect(Set(puzzles.map(\.id)).count == DailyTraining.goal)
        #expect(Set(puzzles.map(\.theme)).count >= 3)
        #expect(Set(puzzles.map(\.difficulty)).count >= 3)
        #expect(try await history.count(on: date, calendar: calendar) == DailyTraining.goal)

        // When
        let reopened = DefaultTrainingPlan(
            puzzleCatalog: catalog,
            progress: history,
        )
        let next = try #require(try await reopened.next(in: discipline))
        let sameSelection = try #require(try await plan.next(in: discipline))

        // Then
        #expect(next.id == sameSelection.id)
        #expect(!puzzles.contains { $0.id == next.id })
    }
}
