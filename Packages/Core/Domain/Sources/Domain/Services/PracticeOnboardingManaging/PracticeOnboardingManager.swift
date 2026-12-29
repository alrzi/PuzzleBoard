// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

final class PracticeOnboardingManager: PracticeOnboardingManaging {
    private let preferences: any PracticeOnboardingPreferences

    var needsFirstMoveTip: Bool {
        !preferences.hasSelectedPiece
    }

    init(preferences: any PracticeOnboardingPreferences) {
        self.preferences = preferences
    }

    func acknowledgeFirstMoveTip() {
        preferences.recordPieceSelection()
    }
}
