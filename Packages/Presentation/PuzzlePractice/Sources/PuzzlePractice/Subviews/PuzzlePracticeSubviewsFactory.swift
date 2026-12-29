// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import LoggingAPI

public struct PuzzlePracticeSubviewsFactory {
    private let logger: any Logger
    private let progress: any PracticeProgressManaging
    private let onboarding: any PracticeOnboardingManaging
    private let clock: any Clock<Duration>

    public init(
        logger: any Logger,
        progress: any PracticeProgressManaging,
        onboarding: any PracticeOnboardingManaging,
        clock: any Clock<Duration>,
    ) {
        self.logger = logger
        self.clock = clock
        self.progress = progress
        self.onboarding = onboarding
    }

    func makePracticeOnboardingModel() -> PracticeOnboardingModel {
        PracticeOnboardingModel(onboarding: onboarding)
    }

    func makePracticeCoachModel(discipline: Discipline) -> PracticeCoachModel {
        PracticeCoachModel(discipline: discipline, clock: clock)
    }

    func makePracticeControlsModel() -> PracticeControlsModel {
        PracticeControlsModel(clock: clock)
    }

    func makePracticeBoardModel(puzzle: Puzzle) -> PracticeBoardModel {
        PracticeBoardModel(puzzle: puzzle)
    }

    func makePracticeProgressModel(puzzle: Puzzle) -> PracticeProgressModel {
        let operations = PracticeProgressOperations(logger: logger, puzzle: puzzle, manager: progress)
        return PracticeProgressModel(progress: operations)
    }
}
