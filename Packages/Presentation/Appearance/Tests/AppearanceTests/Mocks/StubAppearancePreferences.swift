// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Synchronization

final nonisolated class StubAppearancePreferences: AppearancePreferences {
    private let storedTheme = Mutex<BoardTheme>(.forest)
    private let storedAccent = Mutex<BoardTheme?>(nil)
    private let storedPieceSet = Mutex<PlayerPieceSet>(.classic)

    var theme: BoardTheme {
        storedTheme.withLock { $0 }
    }

    var accentOverride: BoardTheme? {
        storedAccent.withLock { $0 }
    }

    var playerPieceSet: PlayerPieceSet {
        storedPieceSet.withLock { $0 }
    }

    func setTheme(_ theme: BoardTheme) {
        storedTheme.withLock { $0 = theme }
    }

    func setAccentOverride(_ accent: BoardTheme?) {
        storedAccent.withLock { $0 = accent }
    }

    func setPlayerPieceSet(_ pieceSet: PlayerPieceSet) {
        storedPieceSet.withLock { $0 = pieceSet }
    }
}
