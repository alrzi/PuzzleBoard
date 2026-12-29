// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import Domain
import SwiftUI

struct PracticeBoardView: View {
    let viewModel: PracticeBoardModel.Display
    let onEventReceived: (PracticeBoardModel.Input) -> Void

    var body: some View {
        PuzzleBoardView(
            discipline: viewModel.puzzle.discipline,
            pieces: viewModel.session.pieces,
            selected: viewModel.session.selected,
            hanging: viewModel.hanging,
            rotated: !viewModel.puzzle.whiteToMove,
            hint: viewModel.hint,
            acceptsTap: viewModel.acceptsMoves,
            replyStep: viewModel.replyStep,
            onReplyLanded: { onEventReceived(.replyLanded) },
            onSquareTapped: { onEventReceived(.squareTapped($0)) },
        )
        .modifier(SolvedBoardFeedback(isComplete: viewModel.isComplete))
        .aspectRatio(1, contentMode: .fit)
        .confirmationDialog(
            .promotionChoice,
            isPresented: Binding(
                get: { viewModel.promotionDestination != nil },
                set: promotionDialogChanged,
            ),
            titleVisibility: .visible,
            presenting: viewModel.promotionDestination,
        ) { destination in
            ForEach(ChessPromotion.allCases, id: \.self) { promotion in
                Button(promotion.name) {
                    onEventReceived(.promotionSelected(promotion, at: destination))
                }
            }
            Button(.cancel, role: .cancel) { onEventReceived(.promotionDismissed) }
        }
        .sensoryFeedback(.selection, trigger: viewModel.historyStepCount)
        .sensoryFeedback(.success, trigger: viewModel.isComplete) { _, completed in completed }
    }

    private func promotionDialogChanged(_ presented: Bool) {
        if !presented {
            onEventReceived(.promotionDismissed)
        }
    }
}
