// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain

/// State shared by the length picker and the confirmation dialog of one recommendation.
@MainActor
struct PracticeChoice {
    private var selection: Int?
    var replacement: TrainingSeries?

    func length(in lengths: [Int]) -> Int? {
        if let selection, lengths.contains(selection) {
            return selection
        }
        return lengths.dropFirst().first ?? lengths.first
    }

    mutating func select(_ length: Int, from lengths: [Int]) {
        guard lengths.contains(length) else {
            return
        }
        selection = length
    }

    mutating func refresh(_ lengths: [Int]) {
        if let selection, !lengths.contains(selection) {
            self.selection = nil
        }
    }

    mutating func cancelReplacement() {
        replacement = nil
    }
}
