// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import SwiftUI

struct PracticeOnboardingView: View {
    let viewModel: PracticeOnboardingModel

    var body: some View {
        if viewModel.showsFirstMoveTip {
            Label(.feedbackInitial, systemImage: SystemSymbol.handTap.rawValue)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("practice-feedback")
        }
    }
}
