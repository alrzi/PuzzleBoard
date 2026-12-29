// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import Domain
@testable import PuzzleData
import Testing

@Suite("Published draughts course solutions")
struct DraughtsCourseTests {
    @Test(arguments: [
        ("international-course-6", [29, 33]),
        ("international-course-14", [3, 8]),
    ])
    func `either published landing completes the lesson`(id: Puzzle.ID, landings: [Int]) async throws {
        // Given
        let catalog = try testCatalog()
        let puzzle = try #require(try await catalog.puzzle(id: id, in: .international))
        let move = try #require(puzzle.solution.first)

        // When
        var reached = Set<Int>()
        for route in move.routes {
            var session = PuzzleSession(puzzle: puzzle)
            for square in route {
                let accepted = session.tap(square)
                try #require(accepted)
            }
            let end = try #require(session.completion?.end)
            reached.insert(end.row * 5 + end.column / 2 + 1)
        }

        // Then
        #expect(reached == Set(landings))
    }
}
