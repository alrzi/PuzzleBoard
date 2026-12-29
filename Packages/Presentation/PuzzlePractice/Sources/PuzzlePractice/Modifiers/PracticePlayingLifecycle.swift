// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import SwiftUI

struct PracticePlayingLifecycle: ViewModifier {
    @Environment(\.scenePhase)
    private var scenePhase

    let viewModel: PuzzlePracticeViewModel
    let board: PracticeBoardModel
    let progress: PracticeProgressModel
    let onSeriesFinished: () -> Void
    let onFeedbackChanged: () -> Void

    func body(content: Content) -> some View {
        let controls = viewModel.controls
        let boardID = ObjectIdentifier(board)
        content
            .task(id: viewModel.example?.requestID) {
                await viewModel.exampleTaskStarted()
            }
            .task(id: progress.refreshRequest) {
                viewModel.onboarding.screenDidAppear()
                await progress.screenDidAppear()
            }
            .task { await controls.titleAppearanceTaskStarted() }
            .task(id: controls.request?.id) {
                await controls.puzzleActionTaskStarted(prepare: viewModel.preparePuzzleAction) { action in
                    viewModel.puzzleActionDidPrepare(action, from: boardID)
                }
            }
            .onChange(of: viewModel.run?.isFinished, initial: true) { _, finished in
                if finished == true {
                    onSeriesFinished()
                }
            }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active {
                    progress.dayMayHaveChanged()
                }
            }
            .onCalendarDayChanged(perform: progress.dayMayHaveChanged)
            .onChange(of: progress.reachedGoalHere) { _, reached in
                if reached, board.isComplete {
                    onFeedbackChanged()
                }
            }
            .onChange(of: viewModel.hintDescription) { _, description in
                if let description {
                    AccessibilityNotification.Announcement(description).post()
                }
            }
            .id(boardID)
            .onDisappear(perform: controls.screenDidDisappear)
    }
}
