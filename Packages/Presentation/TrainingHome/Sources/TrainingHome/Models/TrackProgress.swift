// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation

extension TrackProgress {
    var canOpen: Bool {
        solved < total
    }

    var detail: String {
        if total == 0 {
            return String(localized: .noPuzzlesAvailable)
        }
        if solved == total {
            return String(localized: .allPuzzlesSolved)
        }
        return String(localized: .solvedOfTotal(solved, total))
    }

    var boardSize: String? {
        discipline == .chess ? nil : String(localized: .boardSize(discipline.size))
    }
}
