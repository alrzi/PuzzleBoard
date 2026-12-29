// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import SwiftUI

struct PracticeContent<Playing: View>: View {
    let state: PracticeState
    let inSeries: Bool
    let onActionTapped: (PracticeUnavailable.Action) -> Void
    let onTrackFinished: () -> Void
    @ViewBuilder let playing: (PracticeBoardModel, PracticeProgressModel) -> Playing

    var body: some View {
        switch state {
        case .loading:
            ProgressView(.loadingPuzzle)

        case .unavailableTheme:
            PracticeUnavailable(reason: .theme(inSeries: inSeries), onActionTapped: onActionTapped)

        case .failure:
            PracticeUnavailable(reason: .load, onActionTapped: onActionTapped)

        case .exhausted:
            BoardPalette.background.onAppear(perform: onTrackFinished)

        case let .playing(board, progress), let .replacing(board, progress), let .finished(board, progress):
            playing(board, progress)
        }
    }
}
