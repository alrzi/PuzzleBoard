// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AsyncExtensions

final class BoardAppearanceManager: BoardAppearanceManaging {
    private let preferences: any AppearancePreferences
    private let mutableAppearance: CurrentValueAsyncSequence<BoardAppearance>

    var appearanceSequence: CurrentValueAsyncSequenceReadOnly<BoardAppearance> {
        mutableAppearance.readOnly()
    }

    var lastSelectedAppearance: BoardAppearance {
        get async { await mutableAppearance.value }
    }

    init(preferences: any AppearancePreferences) {
        mutableAppearance = CurrentValueAsyncSequence(preferences.storedAppearance)
        self.preferences = preferences
    }

    func set(_ selection: BoardAppearanceSelection) async {
        await mutableAppearance.withValue { [preferences] appearance in
            switch selection {
            case let .theme(theme):
                preferences.setTheme(theme)
                appearance = appearance.with(theme: theme)

            case let .accent(accent):
                preferences.setAccentOverride(accent)
                appearance = appearance.with(accentOverride: accent)

            case let .pieces(pieces):
                preferences.setPlayerPieceSet(pieces)
                appearance = appearance.with(playerPieceSet: pieces)
            }
        }
    }
}
