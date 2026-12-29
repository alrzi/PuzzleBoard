// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import Domain
import SwiftUI

struct PracticeAnalysisMenu: View {
    @Binding var showsHanging: Bool
    let discipline: Discipline
    let onExampleTapped: () -> Void

    var body: some View {
        let supportsHanging = discipline == .chess
        if supportsHanging || discipline.supportsEasierExample {
            Menu {
                if supportsHanging {
                    Toggle(.hangingPieces, isOn: $showsHanging)
                }
                if discipline.supportsEasierExample {
                    Button(.similarPuzzle, action: onExampleTapped)
                }
            } label: {
                PracticeActionLabel(
                    title: .analysisTools,
                    compactTitle: .analysisTools,
                    symbol: showsHanging ? .checkmarkCircle : .squareGrid3x3,
                    isLoading: false,
                )
            }
            .menuStyle(.button)
            .buttonStyle(.glass)
            .buttonBorderShape(.capsule)
            .tint(.primary)
            .accessibilityIdentifier("practice-analysis")
        }
    }
}
