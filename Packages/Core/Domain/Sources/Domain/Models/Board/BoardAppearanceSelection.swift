// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public enum BoardAppearanceSelection: Sendable {
    case theme(BoardTheme)
    case accent(BoardTheme?)
    case pieces(PlayerPieceSet)
}
