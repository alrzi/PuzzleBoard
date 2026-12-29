// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import KeyValueStorage

struct AppearanceDefaults: AppearancePreferences {
    private let store: PreferencesStore

    var theme: BoardTheme {
        BoardTheme(rawValue: store.value(for: ThemeKey.self)) ?? .forest
    }

    var accentOverride: BoardTheme? {
        BoardTheme(rawValue: store.value(for: AccentKey.self))
    }

    var playerPieceSet: PlayerPieceSet {
        PlayerPieceSet(rawValue: store.value(for: PlayerPieceSetKey.self)) ?? .classic
    }

    init(store: PreferencesStore) {
        self.store = store
    }

    func setTheme(_ theme: BoardTheme) {
        store.set(theme.rawValue, for: ThemeKey.self)
    }

    func setAccentOverride(_ accent: BoardTheme?) {
        store.set(accent?.rawValue, for: AccentKey.self)
    }

    func setPlayerPieceSet(_ pieceSet: PlayerPieceSet) {
        store.set(pieceSet.rawValue, for: PlayerPieceSetKey.self)
    }
}

private enum ThemeKey: PreferenceKey {
    static let name = "appearanceTheme"
    static let defaultValue = BoardTheme.forest.rawValue
}

private enum AccentKey: PreferenceKey {
    static let name = "appearanceAccent"
    static let defaultValue = ""
}

private enum PlayerPieceSetKey: PreferenceKey {
    static let name = "appearancePlayerPieceSet"
    static let defaultValue = PlayerPieceSet.classic.rawValue
}
