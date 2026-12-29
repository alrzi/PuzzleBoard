// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

final class DefaultTrainingPlan: TrainingPlan {
    private let puzzleCatalog: any PuzzleCatalog
    private let progress: any TrainingPlanHistory

    init(puzzleCatalog: any PuzzleCatalog, progress: any TrainingPlanHistory) {
        self.puzzleCatalog = puzzleCatalog
        self.progress = progress
    }

    func easierExample(for puzzle: Puzzle) async throws -> Puzzle? {
        guard puzzle.discipline.supportsEasierExample, puzzle.difficulty > 0 else {
            return nil
        }
        let step = TrainingLevel.step(in: puzzle.discipline)
        let target = max(0, puzzle.difficulty - step)
        if let match = try await exampleCandidate(for: puzzle, rating: target) {
            return try await puzzleCatalog.puzzle(id: match.id, in: puzzle.discipline)
        }
        // A sparse theme can have only harder neighbours around the target.
        guard target > 0, let easiest = try await exampleCandidate(for: puzzle, rating: 0) else {
            return nil
        }
        return try await puzzleCatalog.puzzle(id: easiest.id, in: puzzle.discipline)
    }

    func next(in run: TrainingSeriesRun) async throws -> Puzzle? {
        guard !run.isFinished else {
            return nil
        }
        if let puzzle = run.reviewPuzzle {
            return puzzle
        }
        let discipline = run.series.discipline
        let attempts = try await progress.attempts(in: discipline)
        let completed = try await progress.completed(in: discipline)
        let plan = run.recommendation(after: attempts, completed: completed)
        let selection = PuzzleCandidateSelection(rating: plan.target, perTheme: 20, perDirection: 8)
        for excluded in plan.exclusionSets {
            try Task.checkCancellation()
            let candidates = try await puzzleCatalog.candidates(
                in: discipline, using: selection, theme: plan.theme, excluding: excluded,
            )
            if let candidate = plan.select(from: candidates, excluding: excluded) {
                return try await puzzleCatalog.puzzle(id: candidate.id, in: discipline)
            }
        }
        return nil
    }

    func next(
        in discipline: Discipline,
        difficulty: TrainingDifficulty,
        theme: TrainingTheme?,
    ) async throws -> Puzzle? {
        let completed = try await progress.completed(in: discipline)
        let attempts = try await progress.attempts(in: discipline)
        let plan = TrainingRecommendation(
            discipline: discipline,
            attempts: attempts,
            difficulty: difficulty,
            theme: theme,
        )
        let visited = completed.union(attempts.map(\.puzzleID))
        let saved = difficulty == .standard && theme == nil ? try await progress.currentPuzzleID(in: discipline) : nil
        for id in [saved, plan.introduction].compactMap(\.self) where !visited.contains(id) {
            if let puzzle = try await puzzleCatalog.puzzle(id: id, in: discipline) {
                return puzzle
            }
        }
        if let fresh = try await nextPuzzle(for: plan, in: discipline, theme: theme, excluding: visited) {
            return fresh
        }
        // Other unseen puzzles were exhausted. Reopen a previous skip, keeping the last board out.
        guard let last = attempts.last, !visited.subtracting(completed).subtracting([last.puzzleID]).isEmpty else {
            return nil
        }
        return try await nextPuzzle(
            for: plan,
            in: discipline,
            theme: theme,
            excluding: completed.union([last.puzzleID]),
        )
    }

    private func nextPuzzle(
        for plan: TrainingRecommendation,
        in discipline: Discipline,
        theme: TrainingTheme?,
        excluding excluded: Set<Puzzle.ID>,
    ) async throws -> Puzzle? {
        var candidates: [PuzzleCandidate] = []
        // One indexed search per distinct target, even when multiple themes share it.
        for rating in plan.searchRatings {
            try Task.checkCancellation()
            let selection = PuzzleCandidateSelection(rating: rating, perTheme: 12, perDirection: 8)
            let sample = try await puzzleCatalog.candidates(
                in: discipline, using: selection, theme: theme, excluding: excluded,
            )
            candidates.append(contentsOf: sample)
        }
        guard let candidate = plan.select(from: candidates) else {
            return nil
        }
        return try await puzzleCatalog.puzzle(id: candidate.id, in: discipline)
    }

    private func exampleCandidate(for puzzle: Puzzle, rating: Int) async throws -> PuzzleCandidate? {
        try Task.checkCancellation()
        let selection = PuzzleCandidateSelection(rating: rating, perTheme: 12, perDirection: 8)
        let candidates = try await puzzleCatalog.candidates(
            in: puzzle.discipline, using: selection, theme: puzzle.theme, excluding: [puzzle.id],
        )
        try Task.checkCancellation()
        let eligible = candidates.filter { item in
            item.id != puzzle.id && item.theme == puzzle.theme && item.rating < puzzle.difficulty
        }
        return eligible.min { abs($0.rating - rating) < abs($1.rating - rating) }
    }
}
