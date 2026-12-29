// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

struct TrainingSetupManager: TrainingSetupManaging {
    private let puzzleCatalog: any TrainingInventoryReading
    private let preferences: any TrainingSeriesPreferences

    init(puzzleCatalog: any TrainingInventoryReading, preferences: any TrainingSeriesPreferences) {
        self.puzzleCatalog = puzzleCatalog
        self.preferences = preferences
    }

    func inventory(in discipline: Discipline) async throws -> TrainingInventory {
        try await puzzleCatalog.inventory(in: discipline)
    }

    func lastStartedSeries(in discipline: Discipline) -> TrainingSeries? {
        preferences.lastStartedSeries(in: discipline)
    }

    func saveLastStartedSeries(_ series: TrainingSeries) {
        preferences.saveLastStartedSeries(series)
    }
}
