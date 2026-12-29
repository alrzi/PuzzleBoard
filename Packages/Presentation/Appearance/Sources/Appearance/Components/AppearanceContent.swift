// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import Domain
import SwiftUI

struct AppearanceContent: View {
    @Environment(\.verticalSizeClass)
    private var verticalSizeClass

    @Environment(\.dynamicTypeSize)
    private var dynamicTypeSize

    let appearance: BoardAppearance
    let onThemeSelected: (BoardTheme) -> Void
    let onAccentSelected: (BoardTheme?) -> Void
    let onPieceSetSelected: (PlayerPieceSet) -> Void

    var body: some View {
        let isCompact = verticalSizeClass == .compact && !dynamicTypeSize.isAccessibilitySize

        if isCompact {
            HStack(spacing: 24) {
                ScrollView {
                    AppearanceBoardPreview(
                        pieceSet: appearance.playerPieceSet,
                        boardWidth: 208,
                        onPieceSetSelected: onPieceSetSelected,
                    )
                    .padding(.vertical, 8)
                }
                .scrollBounceBehavior(.basedOnSize)
                .defaultScrollAnchor(.center, for: .alignment)
                ScrollView {
                    AppearanceSettings(
                        theme: appearance.theme,
                        accent: appearance.accentOverride,
                        onThemeSelected: onThemeSelected,
                        onAccentSelected: onAccentSelected,
                        isCompact: isCompact,
                    )
                    .padding(.vertical, 8)
                }
                .defaultScrollAnchor(.center, for: .alignment)
            }
            .padding(.horizontal, 20)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        else {
            ScrollView {
                VStack(spacing: 22) {
                    AppearanceBoardPreview(
                        pieceSet: appearance.playerPieceSet,
                        boardWidth: 208,
                        onPieceSetSelected: onPieceSetSelected,
                    )
                    AppearanceSettings(
                        theme: appearance.theme,
                        accent: appearance.accentOverride,
                        onThemeSelected: onThemeSelected,
                        onAccentSelected: onAccentSelected,
                        isCompact: isCompact,
                    )
                }
                .padding(20)
                .frame(maxWidth: .infinity)
            }
        }
    }
}

private struct AppearanceBoardPreview: View {
    @Environment(\.boardPalette)
    private var palette

    @Environment(\.dynamicTypeSize)
    private var dynamicTypeSize

    let pieceSet: PlayerPieceSet
    let boardWidth: CGFloat
    let onPieceSetSelected: (PlayerPieceSet) -> Void

    var body: some View {
        VStack(spacing: 10) {
            BoardThemePreview()
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .frame(maxWidth: boardWidth)
            VStack(alignment: .leading, spacing: 8) {
                Text(.myPieces)
                    .font(.headline)
                    .accessibilityAddTraits(.isHeader)
                LazyVGrid(columns: Array(
                    repeating: GridItem(.flexible(), spacing: 8, alignment: .top),
                    count: dynamicTypeSize.isAccessibilitySize ? 1 : dynamicTypeSize >= .xxLarge ? 2 : 3,
                ), spacing: 8) {
                    ForEach(PlayerPieceSet.allCases, id: \.self) { option in
                        let isSelected = option == pieceSet
                        Button {
                            onPieceSetSelected(option)
                        } label: {
                            VStack(spacing: 6) {
                                HStack(spacing: 0) {
                                    BoardPiece(piece: Piece(kind: .rook, isWhite: true), pieceSet: option)
                                        .background(palette.lightSquare)
                                    BoardPiece(piece: Piece(kind: .queen, isWhite: true), pieceSet: option)
                                        .background(palette.darkSquare)
                                }
                                .aspectRatio(2, contentMode: .fit)
                                .frame(maxWidth: 112)
                                .clipShape(RoundedRectangle(cornerRadius: 7))
                                Text(option.title)
                                    .font(.footnote.weight(.semibold))
                                    .multilineTextAlignment(.center)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .padding(5)
                            .frame(maxWidth: .infinity, minHeight: 44)
                            .background(BoardPalette.panel, in: RoundedRectangle(cornerRadius: 13))
                            .overlay {
                                if isSelected {
                                    RoundedRectangle(cornerRadius: 13)
                                        .strokeBorder(palette.accent, lineWidth: 2)
                                }
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(Text(option.title))
                        .accessibilityAddTraits(isSelected ? .isSelected : [])
                        .accessibilityIdentifier("player-piece-set-" + option.rawValue)
                    }
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }
}
