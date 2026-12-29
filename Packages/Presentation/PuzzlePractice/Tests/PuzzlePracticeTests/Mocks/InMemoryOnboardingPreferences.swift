// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain

final nonisolated class InMemoryOnboardingPreferences: PracticeOnboardingPreferences {
    private(set) var hasSelectedPiece = false

    func recordPieceSelection() {
        hasSelectedPiece = true
    }
}
