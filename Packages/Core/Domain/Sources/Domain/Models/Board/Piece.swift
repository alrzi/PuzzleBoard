// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public struct Piece: Equatable, Sendable {
    public let kind: PieceKind
    public let isWhite: Bool

    public init(kind: PieceKind, isWhite: Bool) {
        self.kind = kind
        self.isWhite = isWhite
    }
}
