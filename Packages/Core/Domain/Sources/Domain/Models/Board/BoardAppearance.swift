// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public struct BoardAppearance: Equatable, Sendable {
    public let theme: BoardTheme
    public let accentOverride: BoardTheme?
    public let playerPieceSet: PlayerPieceSet

    public init(theme: BoardTheme, accentOverride: BoardTheme?, playerPieceSet: PlayerPieceSet) {
        self.theme = theme
        self.accentOverride = accentOverride
        self.playerPieceSet = playerPieceSet
    }
}

extension BoardAppearance {
    func with(theme newTheme: BoardTheme) -> BoardAppearance {
        BoardAppearance(theme: newTheme, accentOverride: accentOverride, playerPieceSet: playerPieceSet)
    }

    func with(accentOverride newAccent: BoardTheme?) -> BoardAppearance {
        BoardAppearance(theme: theme, accentOverride: newAccent, playerPieceSet: playerPieceSet)
    }

    func with(playerPieceSet newPieceSet: PlayerPieceSet) -> BoardAppearance {
        BoardAppearance(theme: theme, accentOverride: accentOverride, playerPieceSet: newPieceSet)
    }
}
