// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import Domain
import Testing

@Suite("Reasons for completed puzzles")
struct PuzzleCompletionTests {
    @Test
    func `mate identifies the checking queen and a flight covered by her king`() throws {
        // Given
        let puzzle = CompletionPositions.queenMate

        // When
        let completion = try solve(puzzle)

        // Then
        guard case let .checkmate(mate) = completion.reason else {
            Issue.record("Expected checkmate")
            return
        }
        #expect(mate.checkers == [Square(row: 4, column: 1)])
        #expect(mate.king == Square(row: 4, column: 0))
        #expect(mate.escape?.square == Square(row: 3, column: 1))
        #expect(mate.escape?.guardSquare == Square(row: 4, column: 2))
    }

    @Test
    func `a discovered mate identifies the piece whose line opened`() throws {
        // Given
        let puzzle = CompletionPositions.discoveredMate

        // When
        let completion = try solve(puzzle)

        // Then
        guard case let .checkmate(mate) = completion.reason else {
            Issue.record("Expected a discovered mate")
            return
        }
        #expect(completion.end == Square(row: 2, column: 5))
        #expect(mate.checkers == [Square(row: 7, column: 6)])
        #expect(mate.king == Square(row: 0, column: 6))
    }

    @Test
    func `a Russian man crowns on an intermediate landing before the solution is revealed`() throws {
        // Given
        let puzzle = CompletionPositions.midJumpPromotion
        var session = PuzzleSession(puzzle: puzzle)
        let path = session.expectedPath
        let crown = Square(row: 7, column: 2)
        let end = try #require(path.last)

        // When
        for square in path.dropLast() {
            let accepted = session.tap(square)
            try #require(accepted)
        }

        // Then
        #expect(session.pieces[crown]?.kind == .crowned)
        #expect(session.completion == nil)

        // When
        let acceptedEnd = session.tap(end)
        let completion = try #require(session.completion)

        // Then
        #expect(acceptedEnd)
        #expect(completion.reason == .promotion(crown))
        #expect(completion.end == Square(row: 2, column: 7))
        #expect(completion.path == path)
    }

    @Test
    func `a capture goal counts exchanges even when the taking man crowns`() throws {
        // Given
        let puzzle = CompletionPositions.materialExchange

        // When
        let completion = try solve(puzzle)

        // Then
        #expect(completion.reason == .captures(.init(taken: 4, lost: 1)))
    }

    @Test
    func `a safe move identifies its start and landing`() throws {
        // Given
        let puzzle = CompletionPositions.safeMove

        // When
        let completion = try solve(puzzle)

        // Then
        #expect(completion.reason == .safeMove)
        #expect(completion.start == Square(row: 4, column: 1))
        #expect(completion.end == Square(row: 5, column: 0))
    }

    @Test
    func `the completion preserves the player's alternate landings`() throws {
        // Given
        let puzzle = CompletionPositions.alternateLandings
        let alternatives = try #require(puzzle.solution.first?.routes)
        let path = try #require(alternatives.last)
        var session = PuzzleSession(puzzle: puzzle)

        // When
        for square in path {
            let accepted = session.tap(square)
            try #require(accepted)
        }

        // Then
        #expect(path != alternatives.first)
        #expect(session.completion?.path == path)
    }

    private func solve(_ puzzle: Puzzle) throws -> PuzzleCompletion {
        var session = PuzzleSession(puzzle: puzzle)
        while !session.isComplete {
            let path = session.expectedPath
            try #require(!path.isEmpty)
            for square in path {
                let accepted = session.tap(square)
                try #require(accepted)
            }
        }
        return try #require(session.completion)
    }
}
