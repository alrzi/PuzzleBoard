// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

struct TrainingSeriesRecommendation {
    private let replacementRating: Int?
    let theme: TrainingTheme
    let target: Int
    let exclusionSets: [Set<Puzzle.ID>]

    init(
        series: TrainingSeries,
        theme: TrainingTheme,
        taken: Set<Puzzle.ID>,
        replacement: Puzzle?,
        attempts: [TrainingAttempt],
        completed: Set<Puzzle.ID>,
    ) {
        self.theme = theme
        replacementRating = replacement?.difficulty
        var excluded = taken
        if let replacement {
            excluded.insert(replacement.id)
        }

        // Keep each theme at its pre-series level.
        let baseline = attempts.filter { !excluded.contains($0.puzzleID) }
        let level = TrainingLevel(discipline: series.discipline, theme: theme, attempts: baseline)
        let offset = switch series.difficulty {
        case .easier: -level.step
        case .standard: 0
        case .harder: level.step
        }
        target = max(300, level.rating + offset, (replacementRating ?? 0) + level.step)

        // Prefer unseen puzzles, then allow repeats, then allow the puzzle being replaced.
        let visited = completed.union(attempts.map(\.puzzleID))
        var pools = [excluded.union(visited)]
        if pools.last != excluded {
            pools.append(excluded)
        }
        if excluded != taken {
            pools.append(taken)
        }
        exclusionSets = pools
    }

    func select(from candidates: [PuzzleCandidate], excluding excluded: Set<Puzzle.ID>) -> PuzzleCandidate? {
        let matching = candidates.filter { $0.theme == theme && !excluded.contains($0.id) }
        let harder = matching.filter { $0.rating > (replacementRating ?? -1) }
        let pool = harder.isEmpty ? matching : harder
        return pool.min { abs($0.rating - target) < abs($1.rating - target) }
    }
}
