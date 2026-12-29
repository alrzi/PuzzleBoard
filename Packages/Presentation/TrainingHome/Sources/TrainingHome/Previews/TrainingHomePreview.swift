// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

#if DEBUG
    import BoardUI
    import Domain
    import LoggingAPI
    import SwiftUI

    private let palette = BoardPalette(theme: .forest, accentOverride: nil)

    #Preview {
        @Previewable @State var model = makeHome()
        NavigationStack {
            TrainingHomeView(viewModel: model) { _ in }
        }
        .environment(\.boardPalette, palette)
        .tint(palette.accent)
    }

    private func makeHome() -> TrainingHomeViewModel {
        TrainingHomeViewModel(
            logger: PreviewLogger(),
            dashboard: PreviewDependencies.makeDashboard(),
            subviewsFactory: .init(
                logger: PreviewLogger(),
                downloads: PreviewDependencies.makeDownloads(),
            ),
        )
    }

    private struct PreviewLogger: Logger {
        func write(_: LogEntry) {}
    }
#endif
