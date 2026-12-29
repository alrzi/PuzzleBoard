// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import SwiftUI

struct PracticeActionGlyph: View {
    @ScaledMetric(relativeTo: .subheadline)
    private var symbolSize: CGFloat = 18

    @State private var showsProgress = false

    let symbol: SystemSymbol
    let isLoading: Bool

    var body: some View {
        Group {
            if isLoading, showsProgress {
                ProgressView()
                    .controlSize(.small)
            }
            else {
                Image(systemName: symbol.rawValue)
                    .font(.system(size: symbolSize, weight: .semibold))
                    .accessibilityHidden(true)
            }
        }
        .frame(width: symbolSize, height: symbolSize)
        .task(id: isLoading) {
            showsProgress = false
            if isLoading {
                try? await Task.sleep(for: .milliseconds(150))
                if !Task.isCancelled {
                    showsProgress = true
                }
            }
        }
    }
}
