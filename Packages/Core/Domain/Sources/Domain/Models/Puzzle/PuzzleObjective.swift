// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public enum PuzzleObjective: Equatable, Sendable {
    case checkmate(moves: Int)
    case equality
    case advantage
    case winning
    case promotion
    case captures(count: Int?)
    case safeMove
    case completeLine
}
