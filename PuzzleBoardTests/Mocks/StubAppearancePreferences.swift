// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain

nonisolated struct StubAppearancePreferences: AppearancePreferences {
    let theme = BoardTheme.forest
    let accentOverride: BoardTheme? = nil
    let playerPieceSet = PlayerPieceSet.classic

    func setTheme(_ theme: BoardTheme) {}
    func setAccentOverride(_ accent: BoardTheme?) {}

    func setPlayerPieceSet(_ pieceSet: PlayerPieceSet) {}
}
