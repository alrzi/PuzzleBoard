// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public protocol TrainingInventoryReading {
    func inventory(in discipline: Discipline) async throws -> TrainingInventory
}
