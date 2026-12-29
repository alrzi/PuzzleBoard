// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import BoardUI
import Domain
import SwiftUI

struct PieceProfileGrid: View {
    @Environment(\.locale)
    private var locale

    @State private var selected = 0
    @Environment(\.dynamicTypeSize)
    private var typeSize

    @Environment(\.colorScheme)
    private var scheme

    let profile: PieceProfile

    var body: some View {
        let columns = min(profile.values.count, typeSize.isAccessibilitySize ? 1 : 3)
        VStack(alignment: .leading, spacing: 12) {
            AnalyticsHeading(title: profile.title)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: columns), spacing: 6) {
                ForEach(profile.values.indices, id: \.self) { index in
                    let item = profile.values[index]
                    Button {
                        selected = index
                    } label: {
                        VStack(spacing: 4) {
                            if let kind = PieceKind(rawValue: item.piece.rawValue) {
                                let piece = Piece(kind: kind, isWhite: scheme == .dark)
                                Image(BoardPiece.resource(for: piece, pieceSet: .classic))
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 36, height: 36)
                                    .accessibilityHidden(true)
                            }
                            else {
                                Text(verbatim: item.piece.glyph).font(.largeTitle).accessibilityHidden(true)
                            }
                            Text(verbatim: item.label).font(.caption).foregroundStyle(.secondary)
                            Text(verbatim: item.rate.percent(in: locale)).font(.headline.monospacedDigit())
                        }
                        .padding(.vertical, 9)
                        .frame(maxWidth: .infinity)
                        .background(.primary.opacity(0.05), in: .rect(cornerRadius: 12))
                        .overlay {
                            if selected == index {
                                RoundedRectangle(cornerRadius: 12).strokeBorder(.tint, lineWidth: 2)
                            }
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityValue(Text(verbatim: item.rate.ratio(in: locale)))
                    .accessibilityAddTraits(selected == index ? .isSelected : [])
                }
            }
            if profile.values.indices.contains(selected) {
                let row = profile.values[selected]
                RateDetail(text: "\(row.label) · \(row.rate.ratio(in: locale)) · \(row.rate.percent(in: locale))")
            }
        }
    }
}

private extension PieceSample.Kind {
    var glyph: String {
        switch self {
        case .pawn: "♟"
        case .knight: "♞"
        case .bishop: "♝"
        case .rook: "♜"
        case .queen: "♛"
        case .king: "♚"
        case .man: "⛀"
        case .crowned: "⛁"
        }
    }
}
