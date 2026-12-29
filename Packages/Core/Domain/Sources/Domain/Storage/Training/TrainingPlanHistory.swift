// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public protocol TrainingPlanHistory {
    func completed(in discipline: Discipline) async throws -> Set<Puzzle.ID>
    func attempts(in discipline: Discipline) async throws -> [TrainingAttempt]
    func currentPuzzleID(in discipline: Discipline) async throws -> Puzzle.ID?
}
