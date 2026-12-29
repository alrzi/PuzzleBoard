// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import CoreGraphics
import Domain

struct BoardLayout {
    let count: Int
    let side: CGFloat
    let rotated: Bool

    var cell: CGFloat {
        side / CGFloat(count)
    }

    func square(row: Int, column: Int) -> Square {
        Square(row: index(row), column: index(column))
    }

    func center(of square: Square) -> CGPoint {
        CGPoint(
            x: (CGFloat(index(square.column)) + 0.5) * cell,
            y: (CGFloat(index(square.row)) + 0.5) * cell,
        )
    }

    private func index(_ value: Int) -> Int {
        rotated ? count - 1 - value : value
    }
}
