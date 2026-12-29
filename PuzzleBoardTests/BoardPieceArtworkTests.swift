// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import BoardUI
import Domain
import SwiftUI
import Testing

@Suite("Player artwork embedded in the app")
struct BoardPieceArtworkTests {
    @Test(arguments: PlayerPieceSet.allCases.filter { $0 != .classic }, [false, true])
    func `each player character is visible and opponents keep their usual pieces`(
        pieceSet: PlayerPieceSet,
        rotated: Bool,
    ) throws {
        // Given
        let kinds: [PieceKind] = [.king, .queen, .rook, .bishop, .knight, .pawn, .man, .crowned]
        var portraits = Set<Data>()
        for kind in kinds {
            let discipline: Discipline = kind == .man || kind == .crowned ? .russian : .chess
            let own = Piece(kind: kind, isWhite: !rotated)
            let opponent = Piece(kind: kind, isWhite: rotated)

            // When
            let character = try cellImage(own, discipline: discipline, rotated: rotated, pieceSet: pieceSet)

            // Then
            #expect(try character != cellImage(nil, discipline: discipline, rotated: rotated, pieceSet: pieceSet))
            #expect(try character != cellImage(own, discipline: discipline, rotated: rotated, pieceSet: .classic))
            #expect(
                try cellImage(opponent, discipline: discipline, rotated: rotated, pieceSet: pieceSet)
                    == cellImage(opponent, discipline: discipline, rotated: rotated, pieceSet: .classic),
            )
            let unique = portraits.insert(character).inserted
            #expect(unique == (kind != .man))
        }
    }

    private func cellImage(
        _ piece: Piece?,
        discipline: Discipline,
        rotated: Bool,
        pieceSet: PlayerPieceSet,
    ) throws -> Data {
        let view = BoardCell(
            square: Square(row: 0, column: 1),
            piece: piece,
            showsPiece: true,
            discipline: discipline,
            layout: BoardLayout(count: discipline.size, side: 320, rotated: rotated),
            selected: false,
            hanging: false,
            leadingEdge: false,
            bottomEdge: false,
            acceptsTap: true,
            onSquareTapped: { _ in },
        )
        .environment(\.playerPieceSet, pieceSet)
        return try #require(ImageRenderer(content: view).uiImage?.pngData())
    }
}
