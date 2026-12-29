// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

#if DEBUG
    struct PreviewPlan: TrainingPlan {
        func easierExample(for _: Puzzle) -> Puzzle? {
            nil
        }

        func next(in run: TrainingSeriesRun) -> Puzzle? {
            next(in: run.series.discipline, difficulty: run.series.difficulty, theme: run.currentTheme)
        }

        func next(in discipline: Discipline, difficulty _: TrainingDifficulty, theme _: TrainingTheme?) -> Puzzle? {
            guard discipline == .chess else {
                return nil
            }
            let queen = Square(row: 3, column: 2)
            let pieces = [
                Square(row: 4, column: 2): Piece(kind: .king, isWhite: true),
                queen: Piece(kind: .queen, isWhite: true),
                Square(row: 4, column: 0): Piece(kind: .king, isWhite: false),
                Square(row: 7, column: 7): Piece(kind: .queen, isWhite: false),
                Square(row: 2, column: 0): Piece(kind: .pawn, isWhite: false),
            ]
            return Puzzle(
                id: "queen-mate",
                discipline: discipline,
                difficulty: 1,
                whiteToMove: true,
                position: PuzzlePosition(pieces: pieces, castlingRooks: [], enPassant: nil),
                solution: [PuzzleMove(routes: [[queen, Square(row: 4, column: 1)]], promotion: nil)],
                objective: .checkmate(moves: 1),
                theme: .mate,
            )
        }
    }
#endif
