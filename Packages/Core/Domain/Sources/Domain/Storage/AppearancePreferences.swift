// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public protocol AppearancePreferences: Sendable {
    var theme: BoardTheme { get }
    var accentOverride: BoardTheme? { get }
    var playerPieceSet: PlayerPieceSet { get }

    func setTheme(_ theme: BoardTheme)
    func setAccentOverride(_ accent: BoardTheme?)
    func setPlayerPieceSet(_ pieceSet: PlayerPieceSet)
}

extension AppearancePreferences {
    var storedAppearance: BoardAppearance {
        BoardAppearance(theme: theme, accentOverride: accentOverride, playerPieceSet: playerPieceSet)
    }
}
