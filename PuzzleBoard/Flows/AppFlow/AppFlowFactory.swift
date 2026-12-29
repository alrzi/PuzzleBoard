// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import PuzzlePractice
import TrainingSetup

struct AppFlowFactory {
    let practiceFactory: PuzzlePracticeFactory
    let setupFactory: TrainingSetupFactory

    func makeTrainingFlow() -> TrainingFlow {
        TrainingFlow(practiceFactory: practiceFactory, setupFactory: setupFactory)
    }
}
