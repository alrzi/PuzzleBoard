// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation
import GRDB

extension TrainingAttemptRecord {
    static func attemptHistory(in discipline: Discipline) -> QueryInterfaceRequest<Self> {
        all().inDiscipline(discipline).order(sequenceColumn)
    }

    static func completedPuzzleIDs(in discipline: Discipline) -> QueryInterfaceRequest<Puzzle.ID> {
        all().inDiscipline(discipline).completed().select(Columns.puzzleID, as: Puzzle.ID.self)
    }

    static func completion(for puzzle: Puzzle) -> QueryInterfaceRequest<Self> {
        all().inDiscipline(puzzle.discipline).completed().filter(Columns.puzzleID == puzzle.id)
    }

    static func completedPuzzles() -> QueryInterfaceRequest<CompletedPuzzle> {
        all().completed().select(Columns.discipline, Columns.puzzleID, as: CompletedPuzzle.self)
    }

    static func completions(in interval: DateInterval) -> QueryInterfaceRequest<PuzzleCompletionTime> {
        all().completed()
            .filter(Columns.occurredAt >= interval.start.timeIntervalSince1970)
            .filter(Columns.occurredAt < interval.end.timeIntervalSince1970)
            .select(Columns.discipline, Columns.occurredAt, as: PuzzleCompletionTime.self)
    }
}

private extension QueryInterfaceRequest where RowDecoder == TrainingAttemptRecord {
    func inDiscipline(_ discipline: Discipline) -> Self {
        filter(TrainingAttemptRecord.Columns.discipline == discipline.rawValue)
    }

    func completed() -> Self {
        filter(TrainingAttemptRecord.Columns.outcome != TrainingOutcome.skipped.rawValue)
    }
}
