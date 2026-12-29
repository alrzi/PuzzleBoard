// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import Domain
import SwiftUI

struct PracticeOptionsButton: View {
    let isEnabled: Bool
    let onOptionsTapped: () -> Void

    var body: some View {
        Button(action: onOptionsTapped) {
            Image(systemName: SystemSymbol.sliderHorizontal3.rawValue)
        }
        .tint(.primary)
        .disabled(!isEnabled)
        .accessibilityLabel(Text(TrainingSeries.themesTitle))
        .accessibilityIdentifier("practice-options")
    }
}
