// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import SwiftUI

struct TrainingHeading: View {
    let onAppearanceTapped: () -> Void

    var body: some View {
        HStack {
            Text(.training)
                .font(.largeTitle.bold())
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 8)
            Button(action: onAppearanceTapped) {
                Label(.appearance, systemImage: SystemSymbol.paintpalette.rawValue)
                    .labelStyle(.iconOnly)
            }
            .buttonStyle(.glass)
            .buttonBorderShape(.circle)
            .controlSize(.large)
            .imageScale(.small)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .tint(.primary)
            .accessibilityIdentifier("appearance")
        }
    }
}
