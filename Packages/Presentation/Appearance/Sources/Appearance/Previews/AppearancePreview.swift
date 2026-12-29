// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

#if DEBUG
    import BoardUI
    import Domain
    import SwiftUI

    private let palette = BoardPalette(theme: .forest, accentOverride: nil)

    #Preview {
        @Previewable @State var model = makeAppearance()
        NavigationStack {
            AppearanceView(viewModel: model) { _ in }
        }
        .environment(\.boardPalette, palette)
        .tint(palette.accent)
    }

    private func makeAppearance() -> AppearanceViewModel {
        let manager = PreviewDependencies.makeAppearanceManager()
        return AppearanceViewModel(manager: manager, writer: AppearanceSelectionWriter(manager: manager))
    }
#endif
