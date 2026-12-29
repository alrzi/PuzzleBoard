// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import SwiftUI

struct BoardCell: View {
    @Environment(\.boardPalette)
    private var palette

    @Environment(\.playerPieceSet)
    private var playerPieceSet

    private var actionHint: LocalizedStringResource {
        if piece?.isWhite == !layout.rotated {
            return .selectThisPiece
        }
        return .moveToThisSquare
    }

    let square: Square
    let piece: Piece?
    let showsPiece: Bool
    let discipline: Discipline
    let layout: BoardLayout
    let selected: Bool
    let hanging: Bool
    let leadingEdge: Bool
    let bottomEdge: Bool
    let acceptsTap: Bool
    let onSquareTapped: (Square) -> Void

    var body: some View {
        let coordinate = BoardNotation.name(of: square, in: discipline)
        let occupant = piece.map(BoardNotation.name(of:)) ?? String(localized: .empty)
        let dark = (square.row + square.column) % 2 == 1
        let labelColor = BoardPalette.ink.opacity(0.75)
        Button {
            onSquareTapped(square)
        } label: {
            ZStack {
                Rectangle().fill(dark ? palette.darkSquare : palette.lightSquare)
                if discipline == .international {
                    if dark {
                        Text(verbatim: coordinate)
                            .font(.system(size: max(7, layout.cell * 0.19), weight: .semibold))
                            .foregroundStyle(labelColor)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                            .padding(1.5)
                    }
                }
                else {
                    if leadingEdge {
                        Text(verbatim: String(discipline.size - square.row))
                            .font(.system(size: max(7, layout.cell * 0.20), weight: .semibold))
                            .foregroundStyle(labelColor)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                            .padding(1.5)
                    }
                    if bottomEdge {
                        Text(verbatim: BoardNotation.file(square.column))
                            .font(.system(size: max(7, layout.cell * 0.20), weight: .semibold))
                            .foregroundStyle(labelColor)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                            .padding(1.5)
                    }
                }
                if selected {
                    Rectangle().fill(palette.hint.opacity(0.34))
                        .overlay {
                            Rectangle().strokeBorder(BoardPalette.ink, style: StrokeStyle(lineWidth: 2.5, dash: [5, 3]))
                        }
                }
                if let piece, showsPiece {
                    BoardPiece(piece: piece, pieceSet: piece.isWhite != layout.rotated ? playerPieceSet : .classic)
                }
            }
            .frame(width: layout.cell, height: layout.cell)
            .overlay(alignment: .topTrailing) {
                if hanging {
                    Image(systemName: SystemSymbol.exclamationmarkCircleFill.rawValue)
                        .font(.system(size: layout.cell * 0.32, weight: .bold))
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(.black, .yellow)
                        .background(.black, in: Circle())
                        .accessibilityHidden(true)
                        .padding(2)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .allowsHitTesting(acceptsTap)
        .accessibilityLabel(.squareContents(coordinate, occupant))
        .accessibilityValue(hanging ? Text(.hanging) : Text(verbatim: ""))
        .accessibilityHint(acceptsTap ? Text(actionHint) : Text(verbatim: ""))
        .accessibilityAddTraits(selected ? .isSelected : [])
        .accessibilityHidden(discipline != .chess && !dark)
        .accessibilityIdentifier("square-\(square.row)-\(square.column)")
    }
}
