// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import KeyValueStorage

struct PracticeOnboardingDefaults: PracticeOnboardingPreferences {
    private let store: PreferencesStore

    var hasSelectedPiece: Bool {
        store.value(for: SelectedPieceKey.self)
    }

    init(store: PreferencesStore) {
        self.store = store
    }

    func recordPieceSelection() {
        store.set(true, for: SelectedPieceKey.self)
    }
}

private enum SelectedPieceKey: PreferenceKey {
    static let name = "practiceHasSelectedPiece"
    static let defaultValue = false
}
