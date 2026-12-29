// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

#if DEBUG
    import BoardUI
    import Domain
    import LoggingAPI
    import PuzzlePractice
    import SwiftUI

    private struct PreviewLogger: Logger {
        func write(_: LogEntry) {}
    }

    private let palette = BoardPalette(theme: .forest, accentOverride: nil)

    #Preview {
        @Previewable @State var model = makePractice()
        NavigationStack {
            PuzzlePracticeFactory.view(
                viewModel: model,
                onTrackFinished: {},
                onThemesTapped: {},
                onSeriesFinished: {},
            )
        }
        .environment(\.boardPalette, palette)
        .tint(palette.accent)
    }

    private func makePractice() -> PuzzlePracticeViewModel {
        let progress = PreviewDependencies.makeProgress()
        let logger = PreviewLogger()
        let factory = PuzzlePracticeFactory(
            plan: PreviewDependencies.makePlan(),
            logger: logger,
            progress: progress,
            runs: PreviewDependencies.makeRuns(),
            subviewsFactory: PuzzlePracticeSubviewsFactory(
                logger: logger,
                progress: progress,
                onboarding: PreviewDependencies.makeOnboarding(),
                clock: ContinuousClock(),
            ),
        )
        return factory.viewModel(mode: .single(discipline: .chess, difficulty: .standard, theme: .mate))
    }
#endif
