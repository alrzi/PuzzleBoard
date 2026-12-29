// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

public enum TrainingCountText {
    public static func puzzles(_ count: Int) -> LocalizedStringResource {
        .puzzleCount(count)
    }

    public static func moves(_ count: Int) -> String {
        String(localized: .moveCount(count))
    }

    public static func checkers(_ count: Int) -> String {
        String(localized: .checkerCount(count))
    }
}
