// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain

struct PuzzleCandidateIndex {
    private let candidatesByTheme: [TrainingTheme: [PuzzleCandidate]]

    var inventory: TrainingInventory {
        TrainingInventory(counts: candidatesByTheme.mapValues(\.count), isPartial: false)
    }

    init(_ candidates: [PuzzleCandidate]) {
        candidatesByTheme = Dictionary(grouping: candidates, by: \.theme).mapValues { group in
            group.sorted { ($0.rating, $0.id) < ($1.rating, $1.id) }
        }
    }

    func candidates(
        using selection: PuzzleCandidateSelection,
        theme: TrainingTheme?,
        excluding excludedPuzzleIDs: Set<Puzzle.ID>,
    ) throws -> [PuzzleCandidate] {
        let themes = theme.map { [$0] } ?? candidatesByTheme.keys.sorted { $0.rawValue < $1.rawValue }
        let selector = NearestRatingSelector<PuzzleCandidate>(selection: selection, excluding: excludedPuzzleIDs)
        return try themes.flatMap { trainingTheme -> [PuzzleCandidate] in
            guard let candidates = candidatesByTheme[trainingTheme] else {
                return []
            }
            let pivot = firstIndex(in: candidates, atLeast: selection.rating)
            var lowerRated = candidates[..<pivot].reversed().makeIterator()
            var higherRated = candidates[pivot...].makeIterator()
            return try selector.select(
                nextLower: { lowerRated.next() },
                nextHigher: { higherRated.next() },
                batchSize: selection.perTheme,
            ) { $0 }
        }
    }

    private func firstIndex(in candidates: [PuzzleCandidate], atLeast rating: Int) -> Int {
        var lowerBound = candidates.startIndex
        var upperBound = candidates.endIndex
        while lowerBound < upperBound {
            let middle = lowerBound + (upperBound - lowerBound) / 2
            if candidates[middle].rating < rating {
                lowerBound = middle + 1
            }
            else {
                upperBound = middle
            }
        }
        return lowerBound
    }
}
