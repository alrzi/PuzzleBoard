// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import SwiftUI

struct AppearanceView: View {
    enum Event {
        case doneTapped
    }

    let viewModel: AppearanceViewModel
    let onEventReceived: (Event) -> Void

    var body: some View {
        ZStack {
            if let appearance = viewModel.appearance {
                AppearanceContent(
                    appearance: appearance,
                    onThemeSelected: viewModel.themeSelected,
                    onAccentSelected: viewModel.accentSelected,
                    onPieceSetSelected: viewModel.pieceSetSelected,
                )
            }
            else {
                ProgressView()
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(BoardPalette.background)
        .task { await viewModel.screenLoadTaskStarted() }
        .navigationTitle(Text(.appearance))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button(.done) { onEventReceived(.doneTapped) }
            }
        }
    }
}
