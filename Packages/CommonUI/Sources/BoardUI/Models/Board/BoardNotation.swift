// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation

public enum BoardNotation {
    public static func name(of discipline: Discipline) -> LocalizedStringResource {
        switch discipline {
        case .chess: .chess
        case .russian: .russianDraughts
        case .international: .internationalDraughts
        }
    }

    public static func name(of square: Square, in discipline: Discipline) -> String {
        if discipline == .international, (square.row + square.column) % 2 == 1 {
            return String(square.row * 5 + square.column / 2 + 1)
        }
        return "\(file(square.column))\(discipline.size - square.row)"
    }

    static func file(_ column: Int) -> String {
        String(UnicodeScalar(UInt8(ascii: "a") + UInt8(column)))
    }

    public static func name(of piece: Piece) -> String {
        switch (piece.kind, piece.isWhite) {
        case (.king, true): String(localized: .whiteKing)
        case (.king, false): String(localized: .blackKing)
        case (.queen, true): String(localized: .whiteQueen)
        case (.queen, false): String(localized: .blackQueen)
        case (.rook, true): String(localized: .whiteRook)
        case (.rook, false): String(localized: .blackRook)
        case (.bishop, true): String(localized: .whiteBishop)
        case (.bishop, false): String(localized: .blackBishop)
        case (.knight, true): String(localized: .whiteKnight)
        case (.knight, false): String(localized: .blackKnight)
        case (.pawn, true): String(localized: .whitePawn)
        case (.pawn, false): String(localized: .blackPawn)
        case (.man, true): String(localized: .whiteChecker)
        case (.man, false): String(localized: .blackChecker)
        case (.crowned, true): String(localized: .whiteCrownedChecker)
        case (.crowned, false): String(localized: .blackCrownedChecker)
        }
    }
}
