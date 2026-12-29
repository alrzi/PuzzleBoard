// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import SwiftUI

struct PracticeTurnHeader: View {
    let turnTitle: LocalizedStringResource
    let whiteToMove: Bool
    let moveProgress: LocalizedStringResource?
    let phase: PracticeControlsModel.TitlePhase

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) {
                PracticeTurnLabel(turnTitle: turnTitle, whiteToMove: whiteToMove, phase: phase)
                    .fixedSize()
                Spacer(minLength: 0)
                PracticeMoveCount(progress: moveProgress)
                    .fixedSize()
            }
            VStack(alignment: .leading, spacing: 2) {
                PracticeTurnLabel(turnTitle: turnTitle, whiteToMove: whiteToMove, phase: phase)
                PracticeMoveCount(progress: moveProgress)
            }
        }
    }
}

private struct PracticeMoveCount: View {
    let progress: LocalizedStringResource?

    var body: some View {
        if let progress {
            Text(progress)
                .font(.footnote.monospacedDigit())
                .foregroundStyle(.secondary)
        }
    }
}

private struct PracticeTurnLabel: View {
    @Environment(\.boardPalette)
    private var palette

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    @ScaledMetric(relativeTo: .subheadline)
    private var turnMarkerSize: CGFloat = 10

    let turnTitle: LocalizedStringResource
    let whiteToMove: Bool
    let phase: PracticeControlsModel.TitlePhase

    var body: some View {
        let highlightTurn = phase == .appearing && !reduceMotion
        HStack(spacing: 7) {
            Circle()
                .fill(whiteToMove ? Color.white : Color(white: 0.1))
                .strokeBorder(highlightTurn ? palette.accent : Color.primary.opacity(0.65), lineWidth: 1)
                .frame(width: turnMarkerSize, height: turnMarkerSize)
                .shadow(color: palette.accent.opacity(highlightTurn ? 0.9 : 0), radius: 3)
                .animation(reduceMotion ? nil : .easeInOut(duration: 0.18), value: highlightTurn)
                .accessibilityHidden(true)
            ZStack(alignment: .leading) {
                // Reserve the same width for either side when the counter needs a second row.
                Text(.whiteToMove).hidden()
                Text(.blackToMove).hidden()
                Text(turnTitle)
            }
        }
        .font(.subheadline.weight(.semibold))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(turnTitle))
        .accessibilityIdentifier("practice-turn")
    }
}
