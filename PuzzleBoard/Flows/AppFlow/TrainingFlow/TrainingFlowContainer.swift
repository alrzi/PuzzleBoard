// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import PuzzlePractice
import SwiftUI
import TrainingSetup

struct TrainingFlowContainer: View {
    private var setupBinding: Binding<TrainingSetupViewModel?> {
        let id = flow.setup?.id
        return Binding(get: { flow.setup }, set: { value in
            if value == nil, let id {
                flow.setupDismissed(from: id)
            }
        })
    }

    let flow: TrainingFlow
    let onTrainingEventReceived: (TrainingFlow.Event) -> Void

    var body: some View {
        if let model = flow.practice {
            let practiceID = ObjectIdentifier(model)
            PuzzlePracticeFactory.view(
                viewModel: model,
                onTrackFinished: {
                    if let event = flow.trackExhausted(from: practiceID) {
                        onTrainingEventReceived(event)
                    }
                },
                onThemesTapped: { flow.themesTapped(from: practiceID) },
                onSeriesFinished: { flow.seriesFinished(from: practiceID) },
            )
            .id(practiceID)
            .disabled(flow.setup != nil)
            .sheet(item: setupBinding) { setup in
                let setupID = setup.id
                NavigationStack {
                    TrainingSetupFactory.view(
                        viewModel: setup,
                        onCloseTapped: { flow.setupDismissed(from: setupID) },
                        onStartTapped: { flow.seriesStarted($0, from: setupID) },
                        onReviewTapped: { flow.reviewTapped(from: setupID) },
                    )
                }
            }
        }
    }
}
