// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import SwiftUI

public struct BoardThemePreview: View {
    private static let start = Square(row: 3, column: 0)
    private static let end = Square(row: 1, column: 2)

    private static let pieces: [Square: Piece] = [
        start: Piece(kind: .bishop, isWhite: true),
        Square(row: 3, column: 1): Piece(kind: .knight, isWhite: true),
        Square(row: 3, column: 2): Piece(kind: .queen, isWhite: true),
        Square(row: 3, column: 3): Piece(kind: .king, isWhite: true),
        Square(row: 2, column: 0): Piece(kind: .rook, isWhite: true),
        Square(row: 2, column: 3): Piece(kind: .pawn, isWhite: true),
        end: Piece(kind: .rook, isWhite: false),
        Square(row: 0, column: 0): Piece(kind: .king, isWhite: false),
    ]

    public init() {}

    public var body: some View {
        // geometry-reader-reason: the preview shares one cell size with the real board cells and hint path.
        GeometryReader { proxy in
            let layout = BoardLayout(count: 4, side: min(proxy.size.width, proxy.size.height), rotated: false)
            ZStack(alignment: .topLeading) {
                Grid(horizontalSpacing: 0, verticalSpacing: 0) {
                    ForEach(0..<4) { row in
                        GridRow {
                            ForEach(0..<4) { column in
                                let square = Square(row: row, column: column)
                                BoardCell(
                                    square: square,
                                    piece: Self.pieces[square],
                                    showsPiece: true,
                                    discipline: .chess,
                                    layout: layout,
                                    selected: square == Self.start,
                                    hanging: false,
                                    leadingEdge: false,
                                    bottomEdge: false,
                                    acceptsTap: false,
                                ) { _ in }
                            }
                        }
                    }
                }
                BoardHintOverlay(hint: .route([Self.start, Self.end]), layout: layout)
            }
            .frame(width: layout.side, height: layout.side)
        }
        .aspectRatio(1, contentMode: .fit)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
