// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import SwiftUI

struct BoardReplyMotion: View {
    @Environment(\.boardPalette)
    private var palette

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion
    @State private var landed = false

    let step: PuzzleReplyStep
    let layout: BoardLayout
    let onReplyLanded: () -> Void

    var body: some View {
        ZStack(alignment: .topLeading) {
            ForEach([step.move.from, step.move.to], id: \.self) { square in
                Rectangle()
                    .strokeBorder(BoardPalette.ink.opacity(0.75), lineWidth: 2)
                    .background(palette.hint.opacity(0.28))
                    .frame(width: layout.cell, height: layout.cell)
                    .position(layout.center(of: square))
            }
            ForEach([step.move, step.rook].compactMap(\.self), id: \.from) { move in
                if let piece = step.pieces[move.from] {
                    BoardPiece(piece: piece, pieceSet: .classic)
                        .frame(width: layout.cell, height: layout.cell)
                        .position(layout.center(of: landed ? move.to : move.from))
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .task {
            try? await Task.sleep(for: .milliseconds(180))
            guard !Task.isCancelled else {
                return
            }
            await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.38), completionCriteria: .removed) {
                    landed = true
                } completion: {
                    continuation.resume()
                }
            }
            if !Task.isCancelled {
                onReplyLanded()
            }
        }
    }
}
