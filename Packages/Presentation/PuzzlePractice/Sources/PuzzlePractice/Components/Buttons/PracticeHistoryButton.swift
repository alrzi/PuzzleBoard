// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import Domain
import SwiftUI

struct PracticeHistoryButton: View {
    let direction: PuzzleSession.HistoryStep
    let isEnabled: Bool
    let onHistoryStepTapped: (PuzzleSession.HistoryStep) -> Void

    var body: some View {
        let isBackward = direction == .backward
        let symbol = isBackward ? SystemSymbol.arrowUturnBackward : .arrowUturnForward

        Button {
            onHistoryStepTapped(direction)
        } label: {
            Image(systemName: symbol.rawValue)
        }
        .tint(.primary)
        .disabled(!isEnabled)
        .accessibilityLabel(isBackward ? .stepBack : .stepForward)
        .accessibilityIdentifier(isBackward ? "practice-step-back" : "practice-step-forward")
    }
}
