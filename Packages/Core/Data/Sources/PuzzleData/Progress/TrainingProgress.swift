// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation
import GRDB
import KeyValueStorage
import LoggingAPI

final class TrainingProgress: TrainingProgressStore {
    enum WidgetPublication {
        case disabled
        case enabled(any WidgetUpdating)

        init(store: PreferencesStore) {
            guard let scoped = try? store.scoped(to: TrainingWidgetDefaults.domain) else {
                self = .disabled
                return
            }
            self = .enabled(TrainingWidgetUpdater(defaults: TrainingWidgetDefaults(store: scoped)))
        }
    }

    private let logger: any Logger
    private let connection: @Sendable () async throws -> any DatabaseWriter
    private let widget: WidgetPublication

    init(
        logger: any Logger,
        connection: @escaping @Sendable () async throws -> any DatabaseWriter,
        widget: WidgetPublication,
    ) {
        self.logger = logger
        self.widget = widget
        self.connection = connection
    }
}

extension TrainingProgress: TrainingPlanHistory {
    func completed(in discipline: Discipline) async throws -> Set<Puzzle.ID> {
        try await connection().read { db in
            try TrainingAttemptRecord.completedPuzzleIDs(in: discipline).fetchSet(db)
        }
    }

    func attempts(in discipline: Discipline) async throws -> [TrainingAttempt] {
        try await connection().read { db in
            let attemptHistory = try TrainingAttemptRecord.attemptHistory(in: discipline).fetchAll(db)
            return try attemptHistory.map { try $0.attempt }
        }
    }

    func currentPuzzleID(in discipline: Discipline) async throws -> Puzzle.ID? {
        try await connection().read { db in
            try TrainingDraftRecord.fetchOne(db, key: discipline.rawValue)?.puzzleID
        }
    }
}

extension TrainingProgress: TrainingOverview {
    func completedPuzzleIDs() async throws -> [Discipline: Set<Puzzle.ID>] {
        try await connection().read { db in
            let completions = try TrainingAttemptRecord.completedPuzzles().fetchCursor(db)
            let emptyProgress = Discipline.allCases.map { ($0, Set<Puzzle.ID>()) }
            var completedIDsByDiscipline = Dictionary(uniqueKeysWithValues: emptyProgress)
            while let puzzle = try completions.next() {
                completedIDsByDiscipline[puzzle.discipline, default: []].insert(puzzle.puzzleID)
            }
            return completedIDsByDiscipline
        }
    }
}

extension TrainingProgress: TrainingPracticeProgress {
    func record(_ event: TrainingEvent) async throws {
        try await write(.event(event.action)) { db in
            if case .started = event.action {
                try TrainingRunRecord(run: event.run).insert(db)
            }
            try TrainingEventRecord(event: event).insert(db)
        }
    }

    func remember(_ puzzle: Puzzle) async throws {
        try await write(.draft) { db in
            guard try TrainingAttemptRecord.completion(for: puzzle).isEmpty(db) else {
                return
            }
            try TrainingDraftRecord(discipline: puzzle.discipline.rawValue, puzzleID: puzzle.id).upsert(db)
        }
    }

    @discardableResult
    func record(_ puzzle: Puzzle, result: TrainingAttemptResult) async throws -> Bool {
        guard result.date.timeIntervalSince1970.isFinite else {
            logger.error(StorageLogEvent.invalidAttemptDate)
            throw TrainingProgressError.invalidAttemptDate
        }
        let recorded = try await write(.attempt) { db in
            guard try TrainingAttemptRecord.completion(for: puzzle).isEmpty(db) else {
                return false
            }
            try TrainingAttemptRecord(puzzle: puzzle, result: result).insert(db)
            try TrainingDraftRecord
                .filter(TrainingDraftRecord.Columns.discipline == puzzle.discipline.rawValue)
                .filter(TrainingDraftRecord.Columns.puzzleID == puzzle.id)
                .deleteAll(db)
            return true
        }
        if recorded {
            await publishToday()
        }
        return recorded
    }

    private func write<Value: Sendable>(
        _ operation: StorageLogEvent.Write,
        changes: @escaping @Sendable (Database) throws -> Value,
    ) async throws -> Value {
        let database = try await connection()
        do {
            return try await database.write(changes)
        }
        catch {
            if !(error is CancellationError) {
                logger.error(StorageLogEvent.failed(operation, error: error))
            }
            throw error
        }
    }
}

extension TrainingProgress: DailyProgressPublishing {
    func publishToday() async {
        let date = Date()
        let calendar = Calendar.current
        guard case let .enabled(updater) = widget else {
            return
        }
        guard let counts = try? await counts(on: date, calendar: calendar) else {
            return
        }
        updater.update(
            day: calendar.startOfDay(for: date),
            solved: counts.values.reduce(0, +),
            goal: DailyTraining.goal,
        )
    }
}

extension TrainingProgress: DailyTrainingCounts {
    func counts(on date: Date, calendar: Calendar) async throws -> [Discipline: Int] {
        guard let day = calendar.dateInterval(of: .day, for: date) else {
            return Dictionary(uniqueKeysWithValues: Discipline.allCases.map { ($0, 0) })
        }
        let counts = try await completionCounts(in: day, calendar: calendar)[day.start, default: [:]]
        return Dictionary(uniqueKeysWithValues: Discipline.allCases.map { ($0, counts[$0, default: 0]) })
    }
}

extension TrainingProgress: TrainingActivity {
    func completionCounts(in interval: DateInterval, calendar: Calendar) async throws -> [Date: [Discipline: Int]] {
        let database = try await connection()
        do {
            return try await database.read { db in
                let completions = try TrainingAttemptRecord.completions(in: interval).fetchCursor(db)
                var counts: [Date: [Discipline: Int]] = [:]
                while let completion = try completions.next() {
                    let day = calendar.startOfDay(for: completion.occurredAt)
                    counts[day, default: [:]][completion.discipline, default: 0] += 1
                }
                return counts
            }
        }
        catch {
            guard !(error is CancellationError) else {
                throw error
            }
            logger.error(StorageLogEvent.completionCountsFailed)
            throw LoggedError(error)
        }
    }
}
