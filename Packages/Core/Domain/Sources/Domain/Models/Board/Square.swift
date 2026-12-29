// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public struct Square: Hashable, Sendable {
    public let row: Int
    public let column: Int

    public init(row: Int, column: Int) {
        self.row = row
        self.column = column
    }
}

extension Square {
    func with(row newRow: Int) -> Square {
        Square(row: newRow, column: column)
    }

    func with(column newColumn: Int) -> Square {
        Square(row: row, column: newColumn)
    }
}

extension Square {
    var adjacentChessSquares: [Square] {
        let bounds = 0..<Discipline.chess.size
        return (0..<9).compactMap { index in
            let nextRow = row + index / 3 - 1
            let nextColumn = column + index % 3 - 1
            guard index != 4, bounds.contains(nextRow), bounds.contains(nextColumn) else {
                return nil
            }
            return Square(row: nextRow, column: nextColumn)
        }
    }
}
