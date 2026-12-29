// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public struct PuzzleCandidateSelection: DomainSelectionPolicy, Sendable {
    public let rating: Int
    public let perTheme: Int
    public let perDirection: Int

    public var searchRatings: [Int] {
        let center = min(max(rating, 0), Int.max - 120)
        return [center, center - 60, center + 60, center - 120, center + 120]
    }

    public func prefersLower(_ lower: Int, to upper: Int?) -> Bool {
        guard let upper else {
            return true
        }
        return Double(rating) - Double(lower) <= Double(upper) - Double(rating)
    }

    /// Rotate the seek between same-rated cohorts as history grows.
    public func pivotID(for rating: Int, excludedCount: Int) -> Puzzle.ID {
        let alphabet = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz")
        var seed = UInt64(truncatingIfNeeded: rating) &+ UInt64(excludedCount) &* 1_664_525
        return String((0..<5).map { _ in
            seed = seed &* 6_364_136_223_846_793_005 &+ 1
            return alphabet[Int((seed >> 32) % UInt64(alphabet.count))]
        })
    }
}
