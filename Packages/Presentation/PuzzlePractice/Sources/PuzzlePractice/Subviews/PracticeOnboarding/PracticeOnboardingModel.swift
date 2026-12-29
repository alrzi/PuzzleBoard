// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Observation

@Observable
final class PracticeOnboardingModel {
    private let onboarding: any PracticeOnboardingManaging

    private(set) var showsFirstMoveTip = false

    init(onboarding: any PracticeOnboardingManaging) {
        self.onboarding = onboarding
    }

    func screenDidAppear() {
        showsFirstMoveTip = onboarding.needsFirstMoveTip
    }

    func pieceSelected() {
        guard showsFirstMoveTip else {
            return
        }
        onboarding.acknowledgeFirstMoveTip()
        showsFirstMoveTip = false
    }
}
