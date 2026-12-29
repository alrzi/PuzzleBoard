// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation
@testable import PuzzleData
import Synchronization

final class WidgetUpdateSpy: WidgetUpdating {
    private let updates = Mutex<[TrainingWidgetDefaults.Progress]>([])

    var history: [TrainingWidgetDefaults.Progress] {
        updates.withLock { $0 }
    }

    func update(day: Date, solved: Int, goal: Int) {
        updates.withLock { $0.append(.init(day: day, solved: solved, goal: goal)) }
    }
}
