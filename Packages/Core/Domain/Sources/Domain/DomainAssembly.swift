// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public final class DomainAssembly {
    private let puzzleCatalog: any PuzzleCatalog & TrainingInventoryReading
    private let progress: any TrainingPlanHistory & TrainingOverview & TrainingPracticeProgress
    private let appearancePreferences: any AppearancePreferences
    private let seriesPreferences: any TrainingSeriesPreferences
    private let onboardingPreferences: any PracticeOnboardingPreferences

    public init(
        puzzleCatalog: any PuzzleCatalog & TrainingInventoryReading,
        progress: any TrainingPlanHistory & TrainingOverview & TrainingPracticeProgress,
        appearancePreferences: any AppearancePreferences,
        seriesPreferences: any TrainingSeriesPreferences,
        onboardingPreferences: any PracticeOnboardingPreferences,
    ) {
        self.puzzleCatalog = puzzleCatalog
        self.progress = progress
        self.appearancePreferences = appearancePreferences
        self.seriesPreferences = seriesPreferences
        self.onboardingPreferences = onboardingPreferences
    }

    public func makeAppearance() -> any BoardAppearanceManaging {
        BoardAppearanceManager(preferences: appearancePreferences)
    }

    public func makeRuns() -> any TrainingRunsManaging {
        TrainingRuns()
    }

    public func makeTrainingPlan() -> any TrainingPlan {
        DefaultTrainingPlan(puzzleCatalog: puzzleCatalog, progress: progress)
    }

    public func makeDashboard() -> any TrainingDashboardLoading {
        TrainingDashboardLoader(puzzleCatalog: puzzleCatalog, progress: progress)
    }

    public func makePracticeProgress() -> any PracticeProgressManaging {
        PracticeProgressManager(storage: progress)
    }

    public func makeOnboarding() -> any PracticeOnboardingManaging {
        PracticeOnboardingManager(preferences: onboardingPreferences)
    }

    public func makeTrainingSetup() -> any TrainingSetupManaging {
        TrainingSetupManager(puzzleCatalog: puzzleCatalog, preferences: seriesPreferences)
    }
}
