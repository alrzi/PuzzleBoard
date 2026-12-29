// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import KeyValueStorage

struct TrainingSeriesDefaults: TrainingSeriesPreferences {
    private let store: PreferencesStore

    init(store: PreferencesStore) {
        self.store = store
    }

    func lastStartedSeries(in discipline: Discipline) -> TrainingSeries? {
        guard let stored = store.value(for: LastStartedSeriesKey.self)[discipline.rawValue],
              let difficulty = TrainingDifficulty(rawValue: stored.difficulty)
        else {
            return nil
        }
        let themes = stored.themes.compactMap(TrainingTheme.init(rawValue:))
        guard themes.count == stored.themes.count else {
            return nil
        }
        return TrainingSeries(discipline: discipline, themes: themes, length: stored.length, difficulty: difficulty)
    }

    func saveLastStartedSeries(_ series: TrainingSeries) {
        let value = StoredSeries(
            themes: series.themes.map(\.rawValue),
            length: series.length,
            difficulty: series.difficulty.rawValue,
        )
        store.update(LastStartedSeriesKey.self) { $0[series.discipline.rawValue] = value }
    }
}

private struct StoredSeries: Codable {
    let themes: [String]
    let length: Int
    let difficulty: String
}

private enum LastStartedSeriesKey: PreferenceKey {
    static let name = "trainingLastStartedSeries"
    static let defaultValue: [String: StoredSeries] = [:]
}
