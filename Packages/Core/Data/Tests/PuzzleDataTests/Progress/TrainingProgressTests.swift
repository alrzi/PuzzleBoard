// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import Domain
import Foundation
@testable import PuzzleData
import Testing

@Suite("Local training history")
actor TrainingProgressTests {
    @Test
    func `recording the same completion twice publishes only one widget update`() async throws {
        // Given
        let widget = WidgetUpdateSpy()
        let progress = try TrainingProgress(
            logger: DataLoggerSpy(),
            database: makeInMemoryTrainingDatabase(),
            widget: .enabled(widget),
        )
        let position = puzzle(id: "widget", in: .chess)
        let date = Date()
        let result = TrainingAttemptResult(outcome: .independent, mistakeCount: 0, date: date)

        // When
        try await progress.record(position, result: result)
        try await progress.record(position, result: result)

        // Then
        let updates = widget.history
        #expect(updates.count == 1)
        #expect(updates.first?.day == Calendar.current.startOfDay(for: date))
        #expect(updates.first?.solved == 1)
        #expect(updates.first?.goal == DailyTraining.goal)
    }

    @Test
    func `completion queries distinguish disciplines with the same puzzle ID and ignore skipped attempts`(
    ) async throws {
        // Given
        let progress = try TrainingProgress.inMemory()
        let chess = puzzle(id: "shared", in: .chess)
        let russian = puzzle(id: "shared", in: .russian)
        let date = Date(timeIntervalSince1970: 100)
        try await progress.record(chess, result: .init(outcome: .skipped, mistakeCount: 1, date: date))
        try await progress.record(russian, result: .init(outcome: .hinted, mistakeCount: 0, date: date))

        // When
        let completedByDiscipline = try await progress.completedPuzzleIDs()

        // Then
        #expect(completedByDiscipline == [.chess: [], .russian: ["shared"], .international: []])
        #expect(try await progress.completed(in: .chess).isEmpty)
        #expect(try await progress.completed(in: .russian) == ["shared"])
        #expect(try await progress.record(chess, result: .init(outcome: .independent, mistakeCount: 0, date: date)))
        #expect(try await progress.attempts(in: .chess).map(\.outcome) == [.skipped, .independent])
    }

    @Test
    func `the current week combines games and a streak continues across weeks until a missed day`() async throws {
        // Given
        let progress = try TrainingProgress.inMemory()
        let dashboard = try TrainingDashboardLoader(puzzleCatalog: testCatalog(), progress: progress)
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: "America/New_York"))
        calendar.firstWeekday = 2
        let wednesday = try #require(calendar.date(from: DateComponents(year: 2026, month: 3, day: 11)))
        for offset in 1...35 {
            let day = try #require(calendar.date(byAdding: .day, value: -offset, to: wednesday))
            try await progress.record(
                puzzle(id: "day-\(offset)", in: .chess),
                result: .init(outcome: .independent, mistakeCount: 0, date: day),
            )
        }
        try await progress.record(
            puzzle(id: "skip", in: .chess),
            result: .init(outcome: .skipped, mistakeCount: 0, date: wednesday),
        )

        // When
        let week = try await dashboard.load(on: wednesday, calendar: calendar, knownTotals: [:]).week

        // Then
        #expect(week.days.map(\.solved) == [1, 1, 0, nil, nil, nil, nil])
        #expect(week.streak == 35)
        #expect(week.total == 2)

        // When
        for discipline in [Discipline.russian, .international] {
            try await progress.record(
                puzzle(id: "today", in: discipline),
                result: .init(outcome: .hinted, mistakeCount: 0, date: wednesday),
            )
        }
        let updated = try await dashboard.load(on: wednesday, calendar: calendar, knownTotals: [:]).week
        let friday = try #require(calendar.date(byAdding: .day, value: 2, to: wednesday))
        let afterGap = try await dashboard.load(on: friday, calendar: calendar, knownTotals: [:]).week

        // Then
        #expect(updated.todayCount == 2)
        #expect(updated.total == 4)
        #expect(updated.streak == 36)
        #expect(afterGap.streak == 0)
    }

    @Test
    func `concurrent submissions record the first solution once per discipline`() async throws {
        // Given
        let database = try makeInMemoryTrainingDatabase()
        let first = TrainingProgress(logger: DataLoggerSpy(), database: database, widget: .disabled)
        let second = TrainingProgress(logger: DataLoggerSpy(), database: database, widget: .disabled)
        let chess = puzzle(id: "shared-id", in: .chess)
        let russian = puzzle(id: "shared-id", in: .russian)
        let result = TrainingAttemptResult(outcome: .independent, mistakeCount: 0, date: .now)

        // When
        var submissions: [Task<Bool, any Error>] = []
        for _ in 0..<10 {
            submissions.append(submit(chess, result: result, to: first))
            submissions.append(submit(chess, result: result, to: second))
        }
        submissions.append(submit(russian, result: result, to: first))
        var accepted = 0
        for submission in submissions where try await submission.value {
            accepted += 1
        }

        // Then
        #expect(accepted == 2)
        #expect(try await first.completedPuzzleIDs() == [
            .chess: [chess.id],
            .russian: [russian.id],
            .international: [],
        ])
        #expect(try await second.attempts(in: .chess).count == 1)
    }

    @Test
    func `only recording the current puzzle clears the draft and a skip still permits a retry`() async throws {
        // Given
        let progress = try TrainingProgress.inMemory()
        let earlier = puzzle(id: "earlier", in: .chess)
        let current = puzzle(id: "current", in: .chess)
        let date = Date.now
        try await progress.remember(earlier)
        try await progress.remember(current)

        // When
        let skippedEarlier = try await progress.record(
            earlier,
            result: .init(outcome: .skipped, mistakeCount: 0, date: date),
        )
        let currentAfterEarlierSkip = try await progress.currentPuzzleID(in: .chess)
        let skippedCurrent = try await progress.record(
            current,
            result: .init(outcome: .skipped, mistakeCount: 0, date: date),
        )
        let currentAfterOwnSkip = try await progress.currentPuzzleID(in: .chess)
        let beforeRetry = try await progress.count(on: date, calendar: .autoupdatingCurrent)

        // Then
        #expect(skippedEarlier)
        #expect(currentAfterEarlierSkip == current.id)
        #expect(skippedCurrent)
        #expect(currentAfterOwnSkip == nil)
        #expect(beforeRetry == 0)

        // When
        let solved = try await progress.record(
            earlier,
            result: .init(outcome: .hinted, mistakeCount: 0, date: date.addingTimeInterval(-1)),
        )
        let skippedAfterSolve = try await progress.record(
            earlier,
            result: .init(outcome: .skipped, mistakeCount: 0, date: date),
        )

        // Then
        #expect(solved)
        #expect(!skippedAfterSolve)
        let attempts = try await progress.attempts(in: .chess)
        #expect(attempts.map(\.puzzleID) == [earlier.id, current.id, earlier.id])
        #expect(attempts.map(\.outcome) == [.skipped, .skipped, .hinted])
        #expect(try await progress.completed(in: .chess) == [earlier.id])
        #expect(try await progress.attempts(in: .russian).isEmpty)
    }

    @Test
    func `remembering an already solved puzzle preserves the current draft`() async throws {
        // Given
        let progress = try TrainingProgress.inMemory()
        let solved = puzzle(id: "solved", in: .chess)
        let draft = puzzle(id: "draft", in: .chess)
        try await progress.record(solved, result: .init(outcome: .independent, mistakeCount: 0, date: .now))
        try await progress.remember(draft)

        // When
        try await progress.remember(solved)

        // Then
        #expect(try await progress.currentPuzzleID(in: .chess) == draft.id)
    }

    @Test
    func `reopening preserves a draft and the original completion date and outcome`() async throws {
        // Given
        let storage = BootstrapStorage()
        try storage.prepare()
        defer { try? storage.cleanUp() }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: "Europe/Moscow"))
        let midnight = try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 6)))
        let beforeMidnight = midnight.addingTimeInterval(-1)
        let solved = puzzle(id: "solved", in: .chess)
        let draft = puzzle(id: "draft", in: .chess)
        let other = puzzle(id: "other", in: .russian)
        do {
            let progress = TrainingProgress(
                logger: DataLoggerSpy(),
                connection: ProgressDatabase(storage: storage, logger: DataLoggerSpy()).connection,
                widget: .disabled,
            )
            try await progress.remember(solved)
            try await progress.record(solved, result: .init(outcome: .skipped, mistakeCount: 0, date: beforeMidnight))
            try await progress.remember(solved)
            try await progress.record(solved, result: .init(outcome: .revealed, mistakeCount: 3, date: beforeMidnight))
            #expect(try await progress.currentPuzzleID(in: .chess) == nil)
            try await progress.remember(draft)
            try await progress.record(other, result: .init(outcome: .independent, mistakeCount: 0, date: midnight))
        }

        // When
        let reopened = TrainingProgress(
            logger: DataLoggerSpy(),
            connection: ProgressDatabase(storage: storage, logger: DataLoggerSpy()).connection,
            widget: .disabled,
        )
        let duplicate = try await reopened.record(
            solved,
            result: .init(outcome: .independent, mistakeCount: 0, date: midnight),
        )

        // Then
        #expect(!duplicate)
        #expect(try await reopened.currentPuzzleID(in: .chess) == draft.id)
        #expect(try await reopened.currentPuzzleID(in: .russian) == nil)
        #expect(try await reopened.attempts(in: .chess) == [
            TrainingAttempt(
                puzzleID: solved.id,
                rating: solved.difficulty,
                theme: solved.theme,
                outcome: .skipped,
                mistakeCount: 0,
            ),
            TrainingAttempt(
                puzzleID: solved.id,
                rating: solved.difficulty,
                theme: solved.theme,
                outcome: .revealed,
                mistakeCount: 3,
            ),
        ])
        #expect(try await reopened.counts(on: beforeMidnight, calendar: calendar) == [
            .chess: 1,
            .russian: 0,
            .international: 0,
        ])
        #expect(try await reopened.counts(on: midnight, calendar: calendar) == [
            .chess: 0,
            .russian: 1,
            .international: 0,
        ])
    }

    @Test
    func `activity groups only completions in the half-open interval by the requested local day`() async throws {
        // Given
        let progress = try TrainingProgress.inMemory()
        var moscow = Calendar(identifier: .gregorian)
        moscow.timeZone = try #require(TimeZone(identifier: "Europe/Moscow"))
        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = try #require(TimeZone(secondsFromGMT: 0))
        let firstDay = try #require(moscow.date(from: DateComponents(year: 2026, month: 12, day: 5)))
        let secondDay = try #require(moscow.date(from: DateComponents(year: 2026, month: 12, day: 6)))
        let skippedDay = try #require(moscow.date(from: DateComponents(year: 2026, month: 12, day: 7)))
        let lastDay = try #require(moscow.date(from: DateComponents(year: 2026, month: 12, day: 8)))
        let end = try #require(moscow.date(from: DateComponents(year: 2026, month: 12, day: 9)))
        try await progress.record(
            puzzle(id: "before", in: .chess),
            result: .init(outcome: .independent, mistakeCount: 0, date: firstDay.addingTimeInterval(-0.5)),
        )
        try await progress.record(
            puzzle(id: "first", in: .chess),
            result: .init(outcome: .independent, mistakeCount: 0, date: firstDay),
        )
        try await progress.record(
            puzzle(id: "skip", in: .international),
            result: .init(outcome: .skipped, mistakeCount: 0, date: skippedDay),
        )
        try await progress.record(
            puzzle(id: "second", in: .russian),
            result: .init(outcome: .independent, mistakeCount: 0, date: secondDay),
        )
        try await progress.record(
            puzzle(id: "same-day", in: .russian),
            result: .init(outcome: .independent, mistakeCount: 0, date: secondDay.addingTimeInterval(60)),
        )
        try await progress.record(
            puzzle(id: "last", in: .chess),
            result: .init(outcome: .independent, mistakeCount: 0, date: end.addingTimeInterval(-0.5)),
        )
        try await progress.record(
            puzzle(id: "end", in: .chess),
            result: .init(outcome: .independent, mistakeCount: 0, date: end),
        )
        let interval = DateInterval(start: firstDay, end: end)
        let decemberFourthUTC = try #require(utc.date(from: DateComponents(year: 2026, month: 12, day: 4)))
        let decemberFifthUTC = try #require(utc.date(from: DateComponents(year: 2026, month: 12, day: 5)))
        let decemberEighthUTC = try #require(utc.date(from: DateComponents(year: 2026, month: 12, day: 8)))

        // When
        let localCounts = try await progress.completionCounts(in: interval, calendar: moscow)
        let utcCounts = try await progress.completionCounts(in: interval, calendar: utc)

        // Then
        #expect(localCounts == [firstDay: [.chess: 1], secondDay: [.russian: 2], lastDay: [.chess: 1]])
        #expect(utcCounts == [
            decemberFourthUTC: [.chess: 1],
            decemberFifthUTC: [.russian: 2],
            decemberEighthUTC: [.chess: 1],
        ])
    }

    private func submit(
        _ puzzle: Puzzle,
        result: TrainingAttemptResult,
        to progress: TrainingProgress,
    ) -> Task<Bool, any Error> {
        Task {
            self.preconditionIsolated()
            return try await progress.record(puzzle, result: result)
        }
    }

    private func puzzle(id: Puzzle.ID, in discipline: Discipline) -> Puzzle {
        Puzzle(
            id: id,
            discipline: discipline,
            difficulty: 1250,
            whiteToMove: true,
            position: PuzzlePosition(pieces: [:], castlingRooks: [], enPassant: nil),
            solution: [],
            objective: .completeLine,
            theme: .promotion,
        )
    }
}
