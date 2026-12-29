// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import SwiftUI

public struct PuzzleBoardView: View {
    private let discipline: Discipline
    private let pieces: [Square: Piece]
    private let replyStep: PuzzleReplyStep?
    private let onReplyLanded: () -> Void
    private let hanging: Set<Square>
    private let selected: Square?
    private let rotated: Bool
    private let hint: BoardHint
    private let acceptsTap: Bool
    private let onSquareTapped: (Square) -> Void

    public init(
        discipline: Discipline,
        pieces: [Square: Piece],
        selected: Square?,
        hanging: Set<Square>,
        rotated: Bool,
        hint: BoardHint,
        acceptsTap: Bool,
        replyStep: PuzzleReplyStep?,
        onReplyLanded: @escaping () -> Void,
        onSquareTapped: @escaping (Square) -> Void,
    ) {
        self.discipline = discipline
        self.pieces = pieces
        self.selected = selected
        self.hanging = hanging
        self.rotated = rotated
        self.hint = hint
        self.replyStep = replyStep
        self.onReplyLanded = onReplyLanded
        self.acceptsTap = acceptsTap
        self.onSquareTapped = onSquareTapped
    }

    public var body: some View {
        // geometry-reader-reason: cells, capture animation, and hint paths need the same resolved square coordinates during layout.
        GeometryReader { proxy in
            let layout = BoardLayout(
                count: discipline.size,
                side: min(proxy.size.width, proxy.size.height),
                rotated: rotated,
            )
            let displayed = replyStep?.pieces ?? pieces
            ZStack(alignment: .topLeading) {
                VStack(spacing: 0) {
                    ForEach(0..<layout.count, id: \.self) { row in
                        HStack(spacing: 0) {
                            ForEach(0..<layout.count, id: \.self) { column in
                                let square = layout.square(row: row, column: column)
                                BoardCell(
                                    square: square,
                                    piece: displayed[square],
                                    showsPiece: replyStep?.move.from != square && replyStep?.rook?.from != square,
                                    discipline: discipline,
                                    layout: layout,
                                    selected: selected == square,
                                    hanging: hanging.contains(square),
                                    leadingEdge: column == 0,
                                    bottomEdge: row == layout.count - 1,
                                    acceptsTap: acceptsTap,
                                    onSquareTapped: onSquareTapped,
                                )
                            }
                        }
                    }
                }
                if let replyStep {
                    BoardReplyMotion(step: replyStep, layout: layout, onReplyLanded: onReplyLanded)
                        .id(replyStep.move.from)
                }
                BoardHintOverlay(hint: hint, layout: layout)
            }
            .frame(width: layout.side, height: layout.side)
        }
        .aspectRatio(1, contentMode: .fit)
        .clipped()
        .overlay { Rectangle().strokeBorder(.primary.opacity(0.14), lineWidth: 1) }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(.gameBoard)
    }
}
