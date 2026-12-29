// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import Domain
import SwiftUI

struct TrackIcon: View {
    let discipline: Discipline

    var body: some View {
        ZStack {
            switch discipline {
            case .chess:
                BoardPiece(piece: Piece(kind: .rook, isWhite: true), pieceSet: .classic)
                    .frame(width: 68, height: 68)
                    .offset(x: 30, y: 8)
                BoardPiece(piece: Piece(kind: .knight, isWhite: false), pieceSet: .classic)
                    .frame(width: 96, height: 96)
                    .offset(x: -16)

            case .russian, .international:
                let russian = discipline == .russian
                BoardPiece(piece: Piece(kind: .man, isWhite: russian), pieceSet: .classic)
                    .frame(width: 50, height: 50)
                    .offset(x: -15, y: -5)
                BoardPiece(piece: Piece(kind: russian ? .man : .crowned, isWhite: !russian), pieceSet: .classic)
                    .frame(width: 54, height: 54)
                    .offset(x: 14, y: 6)
            }
        }
        .frame(width: discipline == .chess ? 136 : 78)
        .shadow(color: .black.opacity(0.12), radius: 3, y: 3)
        .accessibilityHidden(true)
    }
}
