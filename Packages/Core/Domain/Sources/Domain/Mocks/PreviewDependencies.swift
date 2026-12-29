// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

#if DEBUG
    public enum PreviewDependencies {
        public static func makeAppearanceManager() -> any BoardAppearanceManaging {
            PreviewAppearance()
        }

        public static func makeDashboard() -> any TrainingDashboardLoading {
            PreviewOverview()
        }

        public static func makeDownloads() -> any PuzzleCatalogDownloading {
            PreviewCatalog()
        }

        public static func makeRuns() -> any TrainingRunsManaging {
            PreviewRuns()
        }

        public static func makePlan() -> any TrainingPlan {
            PreviewPlan()
        }

        public static func makeProgress() -> any PracticeProgressManaging {
            PreviewProgress()
        }

        public static func makeOnboarding() -> any PracticeOnboardingManaging {
            PreviewOnboarding()
        }

        public static func makeSetupManager() -> any TrainingSetupManaging {
            PreviewSetup()
        }

        public static func makeStatisticsAgent(
            report: @escaping @Sendable (StatisticsRequest) -> StatisticsResponse,
        ) -> any StatisticsAgent {
            PreviewAgent(response: report)
        }
    }
#endif
