// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation
import GRDB

struct TrainingAttemptRecord: Codable, FetchableRecord, PersistableRecord {
    typealias Columns = CodingKeys

    static let databaseTableName = "training_attempt"
    static let sequenceColumn = Column("sequence")
    static var databaseSelection: [any SQLSelectable] {
        Columns.allCases
    }

    let discipline: String
    let puzzleID: Puzzle.ID
    let rating: Int
    let theme: String
    let outcome: String
    let mistakeCount: Int
    let occurredAt: Date

    var attempt: TrainingAttempt {
        get throws {
            guard let parsedTheme = TrainingTheme(rawValue: theme) else {
                throw TrainingProgressError.unknownTheme(theme)
            }
            guard let parsedOutcome = TrainingOutcome(rawValue: outcome) else {
                throw TrainingProgressError.unknownOutcome(outcome)
            }
            return TrainingAttempt(
                puzzleID: puzzleID,
                rating: rating,
                theme: parsedTheme,
                outcome: parsedOutcome,
                mistakeCount: mistakeCount,
            )
        }
    }

    init(puzzle: Puzzle, result: TrainingAttemptResult) {
        discipline = puzzle.discipline.rawValue
        puzzleID = puzzle.id
        rating = puzzle.difficulty
        theme = puzzle.theme.rawValue
        outcome = result.outcome.rawValue
        mistakeCount = result.mistakeCount
        occurredAt = result.date
    }

    enum CodingKeys: String, CodingKey, ColumnExpression, CaseIterable {
        case discipline
        case puzzleID = "puzzle_id"
        case rating
        case theme
        case outcome
        case mistakeCount = "mistake_count"
        case occurredAt = "occurred_at"
    }

    static func discipline(from row: Row) throws -> Discipline {
        let rawValue = try row.decode(String.self, forColumn: Columns.discipline)
        guard let parsedDiscipline = Discipline(rawValue: rawValue) else {
            throw TrainingProgressError.unknownDiscipline(rawValue)
        }
        return parsedDiscipline
    }

    static func databaseDateEncodingStrategy(for _: String) -> DatabaseDateEncodingStrategy {
        .timeIntervalSince1970
    }

    static func databaseDateDecodingStrategy(for _: String) -> DatabaseDateDecodingStrategy {
        .timeIntervalSince1970
    }
}
