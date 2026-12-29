// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import SwiftUI

struct PracticeExampleView: View {
    let layout: PracticeLayout
    let example: PracticeExample
    let onReturnTapped: () -> Void

    var body: some View {
        switch example {
        case let .playing(board):
            PracticePlayingView(layout: layout) {
                let display = board.display(hint: .hidden, acceptsMoves: board.acceptsMoves, showsHanging: false)
                PracticeBoardView(viewModel: display) { event in
                    _ = board.handle(event, acceptsMoves: board.acceptsMoves)
                }
            } details: {
                Text(.practiceExample)
                    .font(.headline)
                PracticeDetails(
                    message: PracticeDetails.Message(
                        feedback: board.feedback,
                        message: board.feedbackMessage,
                        hint: nil,
                    ),
                    completedRating: board.isComplete ? board.puzzle.difficulty : nil,
                )
            } actions: {
                PracticeOptionButton(
                    title: .backToPuzzle,
                    compactTitle: .backToPuzzle,
                    symbol: .arrowUturnBackward,
                    isLoading: false,
                    canTap: true,
                    onTapped: onReturnTapped,
                )
            }
            .onChange(of: board.feedbackMessage) { _, message in
                AccessibilityNotification.Announcement(message).post()
            }

        case .loading:
            VStack {
                ProgressView(.loadingPuzzle)
                Button(.cancel, action: onReturnTapped)
            }

        case .unavailable, .failure:
            ContentUnavailableView {
                if case .failure = example {
                    Text(.couldntLoadThisPuzzle)
                }
                else {
                    Text(.noExample)
                }
            } actions: {
                Button(.backToPuzzle, action: onReturnTapped)
            }
        }
    }
}
