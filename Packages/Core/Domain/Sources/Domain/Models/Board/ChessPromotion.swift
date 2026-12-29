// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public enum ChessPromotion: String, CaseIterable, Sendable {
    case queen = "q"
    case rook = "r"
    case bishop = "b"
    case knight = "n"

    var kind: PieceKind {
        switch self {
        case .queen: .queen
        case .rook: .rook
        case .bishop: .bishop
        case .knight: .knight
        }
    }
}
