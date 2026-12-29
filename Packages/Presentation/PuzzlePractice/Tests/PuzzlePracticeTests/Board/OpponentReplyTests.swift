// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
@testable import PuzzlePractice
import Testing

@Suite("Showing the opponent's reply")
struct OpponentReplyTests {
    @Test(arguments: Discipline.allCases, [false, true])
    func `the opponent must finish moving before the next turn or completion`(
        discipline: Discipline,
        endsOnReply: Bool,
    ) async throws {
        // Given
        let chess = discipline == .chess
        let start = Square(row: 7, column: 0)
        let end = Square(row: 6, column: chess ? 0 : 1)
        let enemy = Square(row: 2, column: 1)
        let middle = Square(row: 4, column: 3)
        let last = chess ? Square(row: 4, column: 2) : Square(row: 6, column: 5)
        let reply = chess ? [enemy, last] : [enemy, middle, last]
        let white = Piece(kind: chess ? .rook : .man, isWhite: true)
        let black = Piece(kind: chess ? .knight : .man, isWhite: false)
        var pieces = [start: white, enemy: black]
        if !chess {
            pieces[Square(row: 3, column: 2)] = white
            pieces[Square(row: 5, column: 4)] = white
        }
        var solution = [
            PuzzleMove(routes: [[start, end]], promotion: nil),
            PuzzleMove(routes: [reply], promotion: nil),
        ]
        if !endsOnReply {
            solution.append(PuzzleMove(routes: [[end, Square(row: 5, column: 0)]], promotion: nil))
        }
        let puzzle = Puzzle(
            id: "reply",
            discipline: discipline,
            difficulty: 1,
            whiteToMove: true,
            position: PuzzlePosition(pieces: pieces, castlingRooks: [], enPassant: nil),
            solution: solution,
            objective: .completeLine,
            theme: .combination,
        )
        let progress = RecordingPracticeProgress(solvedToday: 0)
        let model = try await loadPractice(puzzle: puzzle, progress: progress)

        // When
        model.send(.squareTapped(start))
        model.send(.squareTapped(end))

        // Then
        let first = try #require(model.board.replyStep)
        #expect(first.move.from == enemy)
        #expect(first.pieces[end] == white)
        #expect(first.pieces[start] == nil)
        #expect(first.pieces[enemy] == black)
        #expect(!model.board.whiteToMove)
        #expect(!model.screen.acceptsMoves)
        #expect(!model.board.canBrowseMoveHistory)
        model.send(.historyStepTapped(.backward))
        #expect(model.board.historyStepCount == 0)
        #expect(model.board.replyStep?.move.from == enemy)
        model.send(.squareTapped(end))
        #expect(model.board.session.selected == nil)

        // When
        for (from, to) in zip(reply, reply.dropFirst()) {
            #expect(!model.board.isComplete)
            let step = try #require(model.board.replyStep)
            #expect(step.move.from == from)
            #expect(step.move.to == to)
            #expect(step.pieces[from] == black)
            model.send(.replyLanded)
        }

        // Then
        #expect(model.board.replyStep == nil)
        #expect(model.board.isComplete == endsOnReply)
        #expect(model.screen.acceptsMoves == !endsOnReply)
        #expect(model.board.whiteToMove)
        #expect(model.board.session.pieces[last] == black)
        if !endsOnReply {
            #expect(model.board.feedbackMessage.contains("→"))
        }
        if !chess {
            #expect(model.board.session.pieces[Square(row: 3, column: 2)] == nil)
            #expect(model.board.session.pieces[Square(row: 5, column: 4)] == nil)
        }

        if endsOnReply {
            #expect(await model.progress.completionSaved())
        }
        let finalPosition = model.board.session.pieces

        // When
        model.send(.historyStepTapped(.backward))

        // Then
        #expect(model.board.session.pieces == first.pieces)
        #expect(model.board.historyStepCount == 1)
        #expect(!model.board.whiteToMove)
        #expect(!model.screen.acceptsMoves)
        #expect(model.board.moveProgress == (endsOnReply ? nil : .moveProgress(1, 2)))
        #expect(model.board.session.remainingPlayerMoves == (endsOnReply ? 0 : 1))

        // When
        model.send(.historyStepTapped(.backward))

        // Then
        #expect(model.board.session.pieces == pieces)
        #expect(!model.board.session.canStepBackward)
        #expect(model.board.whiteToMove)
        #expect(model.board.isComplete == endsOnReply)
        #expect(model.screen.acceptsMoves == !endsOnReply)

        // When
        model.send(.historyStepTapped(.forward))

        // Then
        #expect(model.board.session.pieces == first.pieces)
        #expect(!model.board.whiteToMove)
        #expect(model.board.replyStep == nil)

        // When
        model.send(.historyStepTapped(.forward))

        // Then
        #expect(model.board.session.pieces == finalPosition)
        #expect(model.board.historyStepCount == 4)
        #expect(!model.board.session.canStepForward)
        #expect(model.board.replyStep == nil)
        #expect(model.board.isComplete == endsOnReply)
        #expect(model.progress.today == (endsOnReply ? 1 : 0))
    }
}
