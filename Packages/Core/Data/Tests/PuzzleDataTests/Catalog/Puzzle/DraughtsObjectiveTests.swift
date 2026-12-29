// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import Domain
import Foundation
@testable import PuzzleData
import Testing

@Suite("Reading draughts objectives")
struct DraughtsObjectiveTests {
    @Test(arguments: [
        ("russian-0", PuzzleObjective.promotion),
        ("shadow-ru-01", .captures(count: nil)),
        ("russian-course-57", .safeMove),
        ("russian-1025", .captures(count: 1)),
        ("russian-1000", .captures(count: 2)),
        ("russian-100", .captures(count: 3)),
        ("russian-course-20", .captures(count: 4)),
    ])
    func `the catalog preserves each published goal`(id: Puzzle.ID, expected: PuzzleObjective) async throws {
        // Given
        let catalog = try testCatalog()

        // When
        let puzzle = try #require(try await catalog.puzzle(id: id, in: .russian))

        // Then
        #expect(puzzle.objective == expected)
    }

    @Test(arguments: ["unknown", "take", "take 0", "take -1"])
    func `the data layer rejects an invalid goal`(goal: String) throws {
        // Given
        let payload = """
        {"id":"invalid-goal","difficulty":1,"goal":"\(goal)","whiteToMove":true,
         "position":"\(String(repeating: ".", count: 64))","moves":[[[0,9]]]}
        """
        let record = try JSONCodec.decode(DraughtsPuzzlePayload.self, from: Data(payload.utf8))

        // When
        let error = #expect(throws: PuzzleArchiveError.self) { try record.puzzle(for: .russian, theme: .capture) }

        // Then
        guard case let .invalidPuzzle(id) = error else {
            Issue.record("Expected a puzzle validation error")
            return
        }
        #expect(id == record.id)
    }
}
