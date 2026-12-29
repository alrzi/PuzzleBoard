// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation

final nonisolated class RecordingPracticeProgress: PracticeProgressManaging {
    private var solvedToday: Int
    private(set) var attempts: [Discipline: [TrainingAttempt]] = [:]

    init(solvedToday: Int) {
        self.solvedToday = solvedToday
    }

    private(set) var events: [TrainingEvent] = []

    func record(_ event: TrainingEvent) async {
        events.append(event)
    }

    func start(_: Puzzle) async {}

    func solvedCount(on _: Date, calendar _: Calendar) async -> Int {
        solvedToday
    }

    func submit(_ puzzle: Puzzle, result: TrainingAttemptResult) async -> Bool {
        let alreadySolved = attempts[puzzle.discipline, default: []].contains { attempt in
            attempt.puzzleID == puzzle.id && attempt.outcome != .skipped
        }
        attempts[puzzle.discipline, default: []].append(TrainingAttempt(
            puzzleID: puzzle.id,
            rating: puzzle.difficulty,
            theme: puzzle.theme,
            outcome: result.outcome,
            mistakeCount: result.mistakeCount,
        ))
        if !alreadySolved, result.outcome != .skipped {
            solvedToday += 1
        }
        return !alreadySolved
    }
}
