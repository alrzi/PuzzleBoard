// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

struct PuzzleLoadIndicator: View {
    @State private var isVisible = false

    var body: some View {
        ProgressView()
            .accessibilityLabel(Text(.loadingPuzzle))
            .padding(10)
            .background(.regularMaterial, in: Circle())
            .padding(12)
            .opacity(isVisible ? 1 : 0)
            .accessibilityHidden(!isVisible)
            .allowsHitTesting(false)
            .task {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled else {
                    return
                }
                isVisible = true
            }
    }
}
