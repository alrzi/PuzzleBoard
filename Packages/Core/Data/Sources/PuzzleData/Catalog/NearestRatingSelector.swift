// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain

struct NearestRatingSelector<Candidate: RatedPuzzleCandidate> {
    private let selection: PuzzleCandidateSelection
    private let excludedPuzzleIDs: Set<Puzzle.ID>

    init(selection: PuzzleCandidateSelection, excluding excludedPuzzleIDs: Set<Puzzle.ID>) {
        self.selection = selection
        self.excludedPuzzleIDs = excludedPuzzleIDs
    }

    /// Both sources start at the pivot and advance away from the target rating.
    func select(
        nextLower: () throws -> Candidate?,
        nextHigher: () throws -> Candidate?,
        batchSize: Int,
        matchingCandidates: ([Candidate]) throws -> [PuzzleCandidate],
    ) throws -> [PuzzleCandidate] {
        guard selection.perTheme > 0, batchSize > 0 else {
            return []
        }
        var lowerRated = try nextLower()
        var higherRated = try nextHigher()
        var selected: [PuzzleCandidate] = []
        var batch: [Candidate] = []
        batch.reserveCapacity(batchSize)
        var scanned = 0
        while selected.count < selection.perTheme, lowerRated != nil || higherRated != nil {
            if scanned == 0 {
                try Task.checkCancellation()
            }
            let nearest: Candidate
            if let lower = lowerRated, selection.prefersLower(lower.rating, to: higherRated?.rating) {
                nearest = lower
                lowerRated = try nextLower()
            }
            else if let higher = higherRated {
                nearest = higher
                higherRated = try nextHigher()
            }
            else {
                break
            }
            scanned += 1
            if !excludedPuzzleIDs.contains(nearest.id) {
                batch.append(nearest)
            }
            if scanned == batchSize || (lowerRated == nil && higherRated == nil) {
                if !batch.isEmpty {
                    let matches = try matchingCandidates(batch)
                    selected.append(contentsOf: matches.prefix(selection.perTheme - selected.count))
                    batch.removeAll(keepingCapacity: true)
                }
                scanned = 0
            }
        }
        return selected
    }
}
