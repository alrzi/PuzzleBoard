// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation
import KeyValueStorage

nonisolated struct TrainingWidgetDefaults {
    static let domain = PreferencesDomain.appGroup("group.alrzi.PuzzleBoard")

    nonisolated struct Progress: PreferenceValue {
        let day: Date
        let solved: Int
        let goal: Int
    }

    private let store: PreferencesStore

    init(store: PreferencesStore) {
        self.store = store
    }

    func save(day: Date, solved: Int, goal: Int) {
        store.set(Progress(day: day, solved: solved, goal: goal), for: TodayKey.self)
    }

    func progress(for day: Date) -> Progress {
        let saved = store.value(for: TodayKey.self)
        return Progress(day: day, solved: saved.day == day ? saved.solved : 0, goal: max(1, saved.goal))
    }
}

private nonisolated enum TodayKey: PreferenceKey {
    static let name = "training.today"
    static let defaultValue = TrainingWidgetDefaults.Progress(day: .distantPast, solved: 0, goal: 20)
}
