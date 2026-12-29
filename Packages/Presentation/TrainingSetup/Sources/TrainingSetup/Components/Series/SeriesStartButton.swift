// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import SwiftUI

struct SeriesStartButton: View {
    let title: LocalizedStringResource
    let enabled: Bool
    let onStartTapped: () -> Void

    var body: some View {
        Button(action: onStartTapped) {
            Text(title)
                .font(.headline)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 32)
        }
        .buttonStyle(.glass)
        .buttonBorderShape(.capsule)
        .controlSize(.large)
        .tint(.primary)
        .disabled(!enabled)
        .accessibilityIdentifier("setup-start")
        .padding(.vertical, 8)
    }
}
