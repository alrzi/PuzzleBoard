// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import SwiftUI

struct PracticeCoachView: View {
    let viewModel: PracticeCoachModel
    let onCoachTapped: () -> Void

    var body: some View {
        PracticeOptionButton(
            title: viewModel.actionTitle,
            compactTitle: viewModel.compactActionTitle,
            symbol: viewModel.mode == .route ? .eyeSlash : .lightbulb,
            isLoading: false,
            canTap: true,
            onTapped: onCoachTapped,
        )
        .accessibilityIdentifier("coach-action")
        .sensoryFeedback(.impact(weight: .light), trigger: viewModel.mode) { _, mode in mode != .off }
    }
}
