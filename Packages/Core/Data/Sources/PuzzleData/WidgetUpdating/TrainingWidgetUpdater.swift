// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation
import WidgetKit

struct TrainingWidgetUpdater: WidgetUpdating {
    private let defaults: TrainingWidgetDefaults

    init(defaults: TrainingWidgetDefaults) {
        self.defaults = defaults
    }

    func update(day: Date, solved: Int, goal: Int) {
        defaults.save(day: day, solved: solved, goal: goal)
        WidgetCenter.shared.reloadTimelines(ofKind: "alrzi.PuzzleBoard.training")
    }
}
