// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import Domain
import Foundation
@testable import PuzzleData
import Testing

@Suite("Bundled training positions")
struct PuzzleCatalogTests {
    @Test
    func `bundled database is read only`() throws {
        // Given
        let catalog = try PuzzleCatalogFiles(storage: LocalFileStorage()).puzzleDatabase.openStarter()

        // When
        let configuration = catalog.configuration

        // Then
        #expect(configuration.readonly)
    }

    @Test
    func `catalog totals and adaptive puzzles match each training track`() async throws {
        // Given
        let catalog = try testCatalog()
        let totals: [Discipline: Int] = [.chess: 10849, .russian: 2410, .international: 3746]

        for discipline in Discipline.allCases {
            // When
            let puzzles = try await trainingPuzzles(12, in: discipline, puzzleCatalog: catalog)

            // Then
            #expect(try await catalog.puzzleCount(in: discipline) == totals[discipline])
            #expect(Set(puzzles.map(\.id)).count == 12)
            #expect(puzzles.allSatisfy { $0.discipline == discipline })
            for puzzle in puzzles {
                try verifySolution(of: puzzle)
            }
        }
    }

    @Test
    func `missing completions are counted across more than one batch`() async throws {
        // Given
        let catalog = try testCatalog()
        var completed: Set<Puzzle.ID> = Set((0..<514).map { "missing-\($0)" })
        completed.insert("01bSB")

        // When
        let missing = try await catalog.missingCount(in: .chess, among: completed)

        // Then
        #expect(missing == 514)
    }

    @Test
    func `an official Lichess ID resolves its rating and a playable solution`() async throws {
        // Given
        let catalog = try testCatalog()

        // When
        let entry = try await catalog.puzzle(id: "00008", in: .chess)
        let wrongTrack = try await catalog.puzzle(id: "00008", in: .russian)
        let missing = try await catalog.puzzle(id: "no-such-puzzle", in: .chess)

        // Then
        let puzzle = try #require(entry)
        #expect(puzzle.id == "00008")
        #expect(puzzle.difficulty == 1866)
        #expect(wrongTrack == nil)
        #expect(missing == nil)
        try verifySolution(of: puzzle)
    }

    @Test
    func `the reopened plan selects an unsolved puzzle with obsolete puzzle IDs in history`() async throws {
        // Given
        let storage = BootstrapStorage()
        try storage.prepare()
        defer { try? storage.cleanUp() }
        let completed: Set<Puzzle.ID>
        do {
            let progress = TrainingProgress(
                logger: DataLoggerSpy(),
                connection: ProgressDatabase(storage: storage, logger: DataLoggerSpy()).connection,
                widget: .disabled,
            )
            let catalog = try testCatalog()
            let plan = DefaultTrainingPlan(puzzleCatalog: catalog, progress: progress)
            let draft = try #require(try await plan.next(in: .chess))
            let obsolete = Puzzle(
                id: "obsolete-id",
                discipline: draft.discipline,
                difficulty: draft.difficulty,
                whiteToMove: draft.whiteToMove,
                position: draft.initialPosition,
                solution: draft.solution,
                objective: draft.objective,
                theme: draft.theme,
            )
            let date = Date.now
            try await progress.remember(draft)
            try await progress.record(draft, result: .init(outcome: .independent, mistakeCount: 0, date: date))
            try await progress.record(obsolete, result: .init(outcome: .independent, mistakeCount: 0, date: date))
            completed = [draft.id, obsolete.id]
        }

        // When
        let reopenedCatalog = try testCatalog()
        let reopenedProgress = TrainingProgress(
            logger: DataLoggerSpy(),
            connection: ProgressDatabase(storage: storage, logger: DataLoggerSpy()).connection,
            widget: .disabled,
        )
        let reopenedPlan = DefaultTrainingPlan(puzzleCatalog: reopenedCatalog, progress: reopenedProgress)
        let next = try #require(try await reopenedPlan.next(in: .chess))

        // Then
        #expect(try await reopenedProgress.completed(in: .chess) == completed)
        #expect(!completed.contains(next.id))
    }

    @Test
    func `opening a missing archive fails without creating an empty database`() throws {
        // Given
        let storage = BootstrapStorage()
        let missing = storage.directory

        // When
        #expect(throws: (any Error).self) {
            try SQLiteDatabase(url: missing, isReadOnly: true).open()
        }

        // Then
        #expect(!storage.exists(at: missing))
    }

    @Test
    func `opening a database defers reading the track totals until requested`() async throws {
        // Given
        let storage = BootstrapStorage()
        try storage.prepare()
        defer { try? storage.cleanUp() }
        let url = storage.directory.appending(path: "empty.sqlite")
        try storage.createMarker(at: url)

        // When
        let connection = try SQLiteDatabase(url: url, isReadOnly: true).open()
        let catalog = SQLitePuzzleCatalog(database: connection)

        // Then
        await #expect(throws: (any Error).self) {
            try await catalog.puzzleCount(in: .chess)
        }
    }

    @Test
    func `equivalent landing routes are accepted for flying kings`() async throws {
        // Given
        let catalog = try testCatalog()
        let entry = try await catalog.puzzle(id: "international-132", in: .international)
        let puzzle = try #require(entry)
        let alternatives = try #require(puzzle.solution.first?.routes)
        var positions: [[Square: Piece]] = []

        // When
        for path in alternatives {
            var session = PuzzleSession(puzzle: puzzle)
            for square in path {
                let accepted = session.tap(square)
                try #require(accepted)
            }
            #expect(session.isComplete)
            positions.append(session.pieces)
        }

        // Then
        #expect(positions.count == 2)
        #expect(positions.first == positions.last)
    }

    private func verifySolution(of puzzle: Puzzle) throws {
        var session = PuzzleSession(puzzle: puzzle)
        for (index, move) in puzzle.solution.enumerated() where index.isMultiple(of: 2) {
            let route = try #require(move.routes.first)
            let landing = try #require(route.last)
            for square in route.dropLast() {
                let accepted = session.tap(square)
                try #require(accepted, "Rejected square \(square) in \(puzzle.id) at ply \(index + 1)")
            }
            let accepted = session.tap(landing, promotion: move.promotion)
            try #require(accepted, "Rejected landing in \(puzzle.id) at ply \(index + 1)")
        }
        #expect(session.isComplete, "Incomplete solution for \(puzzle.id)")
    }
}
