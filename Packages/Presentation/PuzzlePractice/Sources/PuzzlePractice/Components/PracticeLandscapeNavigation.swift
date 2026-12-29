// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import SwiftUI

struct PracticeLandscapeNavigation: View {
    @Environment(\.dismiss)
    private var dismiss

    let canLeave: Bool
    let navigation: PracticeNavigationControls.Input

    var body: some View {
        HStack(spacing: 8) {
            Button {
                dismiss()
            } label: {
                Label(.games, systemImage: SystemSymbol.chevronBackward.rawValue)
            }
            .labelStyle(.iconOnly)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .disabled(!canLeave)
            .buttonBorderShape(.capsule)
            .accessibilityLabel(.backToGames)
            .accessibilityIdentifier("practice-landscape-back")

            PracticeNavigationControls(input: navigation)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        }
        .buttonStyle(.glass)
        .buttonBorderShape(.circle)
        .controlSize(.large)
        .imageScale(.small)
        .tint(.primary)
    }
}
