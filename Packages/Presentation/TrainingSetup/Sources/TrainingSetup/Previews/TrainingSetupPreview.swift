// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

#if DEBUG
    import BoardUI
    import Domain
    import SwiftUI

    private let palette = BoardPalette(theme: .forest, accentOverride: nil)

    #Preview(arguments: [Discipline.chess, .russian, .international]) { discipline in
        @Previewable @State var model = TrainingSetupViewModel(
            discipline: discipline,
            run: nil,
            manager: PreviewDependencies.makeSetupManager(),
        )
        NavigationStack {
            TrainingSetupView(viewModel: model) { _ in }
        }
        .environment(\.boardPalette, palette)
        .tint(palette.accent)
    }

    #Preview("RU", traits: .sizeThatFitsLayout, arguments: [Discipline.chess, .russian]) { discipline in
        @Previewable @State var model = TrainingSetupViewModel(
            discipline: discipline,
            run: nil,
            manager: PreviewDependencies.makeSetupManager(),
        )
        NavigationStack {
            TrainingSetupView(viewModel: model) { _ in }
        }
        .environment(\.locale, Locale(identifier: "ru"))
        .environment(\.boardPalette, palette)
        .tint(palette.accent)
        .frame(width: 390, height: discipline == .chess ? 578 : 464)
    }
#endif
