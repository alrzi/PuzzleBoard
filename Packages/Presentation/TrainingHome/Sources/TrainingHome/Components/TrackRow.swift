// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import Domain
import SwiftUI

struct TrackRow: View {
    @Environment(\.colorScheme)
    private var colorScheme

    @Environment(\.dynamicTypeSize)
    private var typeSize

    let track: TrackProgress
    let onDisciplineSelected: (Discipline) -> Void

    var body: some View {
        let chess = track.discipline == .chess
        let tint = track.discipline.cardTint
        let ink = track.discipline.cardInk(in: colorScheme)
        Button {
            onDisciplineSelected(track.discipline)
        } label: {
            VStack(alignment: .leading, spacing: 5) {
                if let size = track.boardSize {
                    ViewThatFits(in: .horizontal) {
                        HStack(alignment: .top, spacing: 4) {
                            Text(verbatim: size).fixedSize()
                            Spacer(minLength: 0)
                            TrackIcon(discipline: track.discipline)
                        }
                        .frame(minHeight: 60, alignment: .top)
                        Text(verbatim: size)
                    }
                    .font(.subheadline.weight(.semibold))
                }
                if chess {
                    HStack(spacing: 4) {
                        Text(BoardNotation.name(of: track.discipline))
                            .font(.title2.bold())
                        if track.canOpen {
                            Image(systemName: SystemSymbol.chevronRight.rawValue)
                                .font(.caption.bold())
                                .accessibilityHidden(true)
                        }
                    }
                }
                else {
                    Text(BoardNotation.name(of: track.discipline))
                        .font(.headline)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text(verbatim: track.detail)
                    .font(chess ? .subheadline : .footnote)
                    .foregroundStyle(ink.opacity(0.84))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.trailing, chess && typeSize < .xxLarge ? 116 : 0)
            .padding(14)
            .frame(
                maxWidth: .infinity,
                minHeight: chess ? 108 : 155,
                maxHeight: chess ? nil : .infinity,
                alignment: chess ? .leading : .topLeading,
            )
            .overlay(alignment: .trailing) {
                if chess, typeSize < .xxLarge {
                    TrackIcon(discipline: track.discipline)
                }
            }
            .foregroundStyle(ink)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .background {
            TrackPattern(chess: chess, tint: tint)
        }
        .background(tint.opacity(colorScheme == .light ? 0.15 : 0.23))
        .background(BoardPalette.panel)
        .disabled(!track.canOpen)
        .accessibilityIdentifier("track-\(track.discipline.rawValue)")
    }
}

private struct TrackPattern: View {
    private static let pattern = Path { path in
        // Nine rows of five dark squares, alternating the starting column.
        for index in 0..<45 {
            let row = index / 5 - 2
            let column = (index % 5) * 2 - (row.isMultiple(of: 2) ? 8 : 7)
            path.addRect(CGRect(x: column, y: row, width: 1, height: 1))
        }
    }

    let chess: Bool
    let tint: Color

    var body: some View {
        Canvas { context, size in
            let side: CGFloat = chess ? 31 : 22
            context.translateBy(x: size.width, y: 0)
            context.rotate(by: .degrees(-12))
            context.scaleBy(x: side, y: side)
            context.fill(Self.pattern, with: .color(tint.opacity(0.25)))
        }
        .mask {
            RadialGradient(
                colors: [.black, .clear],
                center: .topTrailing,
                startRadius: 15,
                endRadius: chess ? 185 : 110,
            )
        }
        .accessibilityHidden(true)
    }
}

private extension Discipline {
    var cardTint: Color {
        switch self {
        case .chess: BoardPalette.cardGreen
        case .russian: BoardPalette.cardOrange
        case .international: BoardPalette.cardPurple
        }
    }

    func cardInk(in colorScheme: ColorScheme) -> Color {
        switch (self, colorScheme) {
        case (.chess, .light): Color(red: 0.08, green: 0.24, blue: 0.18)
        case (.russian, .light): Color(red: 0.35, green: 0.18, blue: 0.08)
        case (.international, .light): Color(red: 0.2, green: 0.16, blue: 0.35)
        default: .primary
        }
    }
}
