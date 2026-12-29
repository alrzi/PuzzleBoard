// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import SwiftUI

struct PracticeUnavailable: View {
    enum Reason {
        case theme(inSeries: Bool)
        case load
    }

    enum Action {
        case series
        case anyTheme
        case retry
    }

    let reason: Reason
    let onActionTapped: (Action) -> Void

    var body: some View {
        switch reason {
        case let .theme(inSeries):
            ContentUnavailableView {
                Label(.noMatchingPuzzleForThisThemeYet, systemImage: SystemSymbol.checkerboardRectangle.rawValue)
            } actions: {
                if inSeries {
                    Button(.seriesChange) { onActionTapped(.series) }
                }
                Button(.anyTheme) { onActionTapped(.anyTheme) }
            }

        case .load:
            ContentUnavailableView {
                Label(.couldntLoadThisPuzzle, systemImage: SystemSymbol.squareGrid3x3.rawValue)
            } actions: {
                Button(.tryAgain) { onActionTapped(.retry) }
            }
        }
    }
}
