// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public protocol TrainingSetupManaging {
    func inventory(in discipline: Discipline) async throws -> TrainingInventory
    func lastStartedSeries(in discipline: Discipline) -> TrainingSeries?
    func saveLastStartedSeries(_ series: TrainingSeries)
}
