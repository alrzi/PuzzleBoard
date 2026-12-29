// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import SwiftUI

struct PuzzlePracticeView: View {
    enum Event {
        case trackExhausted
        case themesTapped
        case seriesFinished
    }

    @Environment(\.verticalSizeClass)
    private var verticalSizeClass

    @Environment(\.dynamicTypeSize)
    private var typeSize

    let viewModel: PuzzlePracticeViewModel
    let onEventReceived: (Event) -> Void

    var body: some View {
        let controls = viewModel.controls
        @Bindable var coach = viewModel.coach
        let sideNavigation = verticalSizeClass == .compact
        let navigationBoardID = viewModel.state.board.map(ObjectIdentifier.init)
        let canLeave = viewModel.state.progress?.canLeavePuzzle ?? true
        let navigation = PracticeNavigationControls.Input(
            state: viewModel.state,
            isChangingPuzzle: controls.isChangingPuzzle || viewModel.example != nil,
            onHistoryStepTapped: { step in
                if let navigationBoardID {
                    viewModel.boardEventReceived(.historyStepTapped(step), from: navigationBoardID)
                }
            },
            onOptionsTapped: { onEventReceived(.themesTapped) },
        )
        let inSeries = viewModel.run != nil
        let message = viewModel.state.board.flatMap { board in
            PracticeDetails.Message(
                feedback: board.feedback,
                message: board.feedbackMessage,
                hint: viewModel.hintDescription,
            )
        }
        PracticeContent(
            state: viewModel.state,
            inSeries: inSeries,
            onActionTapped: unavailableActionTapped,
            onTrackFinished: { onEventReceived(.trackExhausted) },
        ) { board, progress in
            let boardID = ObjectIdentifier(board)
            let layout = PracticeLayout(
                board: viewModel.example?.board ?? board,
                controls: controls,
                run: viewModel.example == nil ? viewModel.run : nil,
                usesSideNavigation: sideNavigation,
                typeSize: typeSize,
            )
            Group {
                if let example = viewModel.example {
                    PracticeExampleView(layout: layout, example: example, onReturnTapped: viewModel.returnToPuzzle)
                }
                else {
                    let display = board.display(
                        hint: viewModel.boardHint,
                        acceptsMoves: viewModel.acceptsMoves,
                        showsHanging: coach.showsHanging,
                    )
                    PracticePlayingView(layout: layout) {
                        PracticeBoardView(viewModel: display) { boardEventReceived($0, from: boardID) }
                    } details: {
                        PracticeProgressView(viewModel: progress, onRetryTapped: progress.retryTapped)
                            .disabled(controls.isChangingPuzzle)
                        if message == nil {
                            PracticeOnboardingView(viewModel: viewModel.onboarding)
                        }
                        if coach.showsHanging, viewModel.acceptsMoves {
                            PracticeAnalysisLegend(isEmpty: display.hanging.isEmpty)
                        }
                        PracticeDetails(
                            message: message,
                            completedRating: board.isComplete ? board.puzzle.difficulty : nil,
                        )
                    } actions: {
                        if !board.isComplete {
                            PracticeAnalysisMenu(
                                showsHanging: $coach.showsHanging,
                                discipline: board.puzzle.discipline,
                                onExampleTapped: viewModel.exampleTapped,
                            )
                            .disabled(!viewModel.canRequestHint || board.promotionDestination != nil)
                            PracticeCoachView(viewModel: viewModel.coach, onCoachTapped: viewModel.coachTapped)
                                .disabled(!viewModel.canRequestHint)
                        }
                        PracticeControlsView(
                            viewModel: viewModel.buttons,
                            onActionTapped: viewModel.puzzleActionTapped,
                            onReplayTapped: viewModel.replayTapped,
                        )
                    }
                }
            }
            .modifier(PracticePlayingLifecycle(
                viewModel: viewModel,
                board: board,
                progress: progress,
                onSeriesFinished: { onEventReceived(.seriesFinished) },
                onFeedbackChanged: announceFeedback,
            ))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onGeometryChange(for: Bool.self) { geometry in
            geometry.size.width > geometry.size.height
        } action: { landscape in
            controls.viewportChanged(isLandscape: landscape)
        }
        .onGeometryChange(for: EdgeInsets.self, of: \.safeAreaInsets, action: controls.safeAreaInsetsChanged)
        .modifier(PracticeActivity(
            isPracticing: viewModel.example == nil,
            onActivityChanged: viewModel.journal.activityChanged,
        ))
        .onDisappear(perform: viewModel.journal.screenDidDisappear)
        .navigationTitle(
            sideNavigation || typeSize.isAccessibilitySize
                ? Text(verbatim: "")
                : Text(BoardNotation.name(of: viewModel.discipline)),
        )
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(sideNavigation || !canLeave)
        .toolbarBackgroundVisibility(sideNavigation ? .hidden : .automatic, for: .navigationBar)
        .toolbar {
            if sideNavigation {
                ToolbarItem(placement: .topBarTrailing) {
                    PracticeLandscapeNavigation(canLeave: canLeave, navigation: navigation)
                }
                .sharedBackgroundVisibility(.hidden)
            }
            else {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    PracticeNavigationControls(input: navigation)
                }
            }
        }
        .task(id: viewModel.loadAttempt) { await viewModel.screenLoadTaskStarted() }
    }

    private func unavailableActionTapped(_ action: PracticeUnavailable.Action) {
        switch action {
        case .series: onEventReceived(.themesTapped)
        case .anyTheme: viewModel.retryTapped(.anyTheme)
        case .retry: viewModel.retryTapped(.same)
        }
    }

    private func boardEventReceived(_ event: PracticeBoardModel.Input, from boardID: ObjectIdentifier) {
        guard let board = viewModel.state.board, ObjectIdentifier(board) == boardID else {
            return
        }
        viewModel.boardEventReceived(event, from: boardID)
        switch event {
        case .squareTapped where board.promotionDestination == nil, .promotionSelected:
            announceFeedback()

        case .replyLanded where board.isComplete:
            announceFeedback()

        default:
            break
        }
    }

    private func announceFeedback() {
        guard case let .playing(board, progress) = viewModel.state,
              !board.feedback.isInitial || viewModel.onboarding.showsFirstMoveTip
        else {
            return
        }
        let message = progress.reachedGoalHere && board.isComplete
            ? String(localized: .completedGoalAnnouncement(progress.dailyTitle, board.feedbackMessage))
            : board.feedbackMessage
        AccessibilityNotification.Announcement(message).post()
    }
}
