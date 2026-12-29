// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public protocol PuzzleCatalog {
    func puzzleCount(in discipline: Discipline) async throws -> Int
    func missingCount(in discipline: Discipline, among ids: Set<Puzzle.ID>) async throws -> Int
    func puzzle(id: Puzzle.ID, in discipline: Discipline) async throws -> Puzzle?
    func candidates(
        in discipline: Discipline,
        using selection: PuzzleCandidateSelection,
        theme: TrainingTheme?,
        excluding ids: Set<Puzzle.ID>,
    ) async throws -> [PuzzleCandidate]
}
