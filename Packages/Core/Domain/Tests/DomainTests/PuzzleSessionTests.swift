// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import Domain
import Testing

@Suite("Playing puzzle solutions")
struct PuzzleSessionTests {
    @Test
    func `an incorrect landing keeps the piece and the captured blockers in place`() {
        // Given
        let start = Square(row: 3, column: 2)
        let stop = Square(row: 5, column: 0)
        let crown = Square(row: 7, column: 2)
        let finish = Square(row: 2, column: 7)
        let victims = [Square(row: 4, column: 1), Square(row: 6, column: 1), Square(row: 3, column: 6)]
        var pieces = Dictionary(uniqueKeysWithValues: victims.map { ($0, Piece(kind: .man, isWhite: true)) })
        pieces[start] = Piece(kind: .man, isWhite: false)
        let puzzle = Puzzle(
            id: "capture",
            discipline: .russian,
            difficulty: 1,
            whiteToMove: false,
            position: PuzzlePosition(pieces: pieces, castlingRooks: [], enPassant: nil),
            solution: [PuzzleMove(routes: [[start, stop, crown, finish]], promotion: nil)],
            objective: .completeLine,
            theme: .combination,
        )
        var session = PuzzleSession(puzzle: puzzle)

        // When
        let acceptedStart = session.tap(start)
        #expect(acceptedStart)
        let acceptedStop = session.tap(stop)
        #expect(acceptedStop)
        let partial = session.pieces
        let invalid = session.tap(finish)

        // Then
        #expect(!invalid)
        #expect(session.pieces == partial)
        #expect(session.pieces[victims[0]] != nil)
        #expect(session.selected == stop)
        #expect(session.expectedPath == [stop, crown, finish])
        #expect(session.remainingPlayerMoves == 1)
        let undidFirstLanding = session.step(.backward)
        #expect(undidFirstLanding)
        #expect(session.pieces == pieces)
        #expect(session.selected == start)
        let redidFirstLanding = session.step(.forward)
        #expect(redidFirstLanding)
        #expect(session.pieces == partial)
        #expect(session.expectedPath == [stop, crown, finish])

        // When
        session.clearSelection()
        let reselected = session.tap(stop)

        // Then
        #expect(reselected)
        #expect(session.selected == stop)
        #expect(session.expectedPath == [stop, crown, finish])

        // When
        let acceptedCrown = session.tap(crown)
        #expect(acceptedCrown)

        // Then
        #expect(session.pieces[crown]?.kind == .crowned)

        // When
        let acceptedFinish = session.tap(finish)
        #expect(acceptedFinish)

        // Then
        #expect(session.pieces == [finish: Piece(kind: .crowned, isWhite: false)])
        #expect(session.isComplete)
        #expect(session.expectedPath.isEmpty)
        #expect(session.remainingPlayerMoves == 0)
        let rejectedFinish = !session.tap(finish)
        #expect(rejectedFinish)
        let returnedToTheCrownedPiece = session.step(.backward)
        #expect(returnedToTheCrownedPiece)
        #expect(session.pieces[crown]?.kind == .crowned)
        #expect(session.pieces[victims[2]] != nil)
        #expect(!session.isComplete)
        #expect(session.hasSolved)
        let acceptedMoveAfterSolve = session.tap(finish)
        #expect(!acceptedMoveAfterSolve)
        let restoredSolution = session.step(.forward)
        #expect(restoredSolution)
        #expect(session.isComplete)
        #expect(!session.canStepForward)
    }

    @Test
    func `only a new accepted move replaces the forward history`() {
        // Given
        let origin = Square(row: 7, column: 0)
        let first = Square(row: 6, column: 0)
        let alternate = Square(row: 5, column: 0)
        let invalid = Square(row: 6, column: 1)
        let enemy = Square(row: 2, column: 1)
        let reply = Square(row: 4, column: 2)
        let finish = Square(row: 1, column: 0)
        let puzzle = Puzzle(
            id: "branch",
            discipline: .chess,
            difficulty: 1,
            whiteToMove: true,
            position: PuzzlePosition(
                pieces: [origin: Piece(kind: .rook, isWhite: true), enemy: Piece(kind: .knight, isWhite: false)],
                castlingRooks: [],
                enPassant: nil,
            ),
            solution: [
                PuzzleMove(routes: [[origin, first], [origin, alternate]], promotion: nil),
                PuzzleMove(routes: [[enemy, reply]], promotion: nil),
                PuzzleMove(routes: [[first, finish], [alternate, finish]], promotion: nil),
            ],
            objective: .completeLine,
            theme: .combination,
        )
        var session = PuzzleSession(puzzle: puzzle)

        // When
        let selectedOrigin = session.tap(origin)
        #expect(selectedOrigin)
        #expect(!session.canStepBackward)
        let playedFirstRoute = session.tap(first)
        #expect(playedFirstRoute)
        let undidReply = session.step(.backward)
        #expect(undidReply)
        #expect(session.pieces[first]?.kind == .rook)
        #expect(session.pieces[enemy]?.kind == .knight)
        let selectedWhileOpponentToMove = session.tap(first)
        #expect(!selectedWhileOpponentToMove)
        #expect(session.expectedPath.isEmpty)
        let returnedToOrigin = session.step(.backward)
        #expect(returnedToOrigin)
        let reselectedOrigin = session.tap(origin)
        #expect(reselectedOrigin)
        let acceptedInvalidMove = session.tap(invalid)
        #expect(!acceptedInvalidMove)

        // Then
        #expect(session.canStepForward)
        let playedAlternateRoute = session.tap(alternate)
        #expect(playedAlternateRoute)
        #expect(!session.canStepForward)
        #expect(session.pieces[alternate]?.kind == .rook)
        #expect(session.pieces[reply]?.kind == .knight)
    }

    @Test
    func `an international man passing through the last row stays a man`() {
        // Given
        let origin = Square(row: 2, column: 3)
        let edge = Square(row: 0, column: 5)
        let final = Square(row: 2, column: 7)
        let puzzle = Puzzle(
            id: "crossing",
            discipline: .international,
            difficulty: 1,
            whiteToMove: true,
            position: PuzzlePosition(
                pieces: [
                    origin: Piece(kind: .man, isWhite: true),
                    Square(row: 1, column: 4): Piece(kind: .man, isWhite: false),
                    Square(row: 1, column: 6): Piece(kind: .man, isWhite: false),
                ],
                castlingRooks: [],
                enPassant: nil,
            ),
            solution: [PuzzleMove(routes: [[origin, edge, final]], promotion: nil)],
            objective: .completeLine,
            theme: .combination,
        )
        var session = PuzzleSession(puzzle: puzzle)

        // When
        let acceptedOrigin = session.tap(origin)
        #expect(acceptedOrigin)
        let acceptedEdge = session.tap(edge)
        #expect(acceptedEdge)

        // Then
        #expect(session.pieces[edge]?.kind == .man)

        // When
        let acceptedFinal = session.tap(final)
        #expect(acceptedFinal)

        // Then
        #expect(session.pieces == [final: Piece(kind: .man, isWhite: true)])
        #expect(session.isComplete)
    }

    @Test
    func `the opponent responds after the player's full turn`() {
        // Given
        let origin = Square(row: 4, column: 2)
        let destination = Square(row: 2, column: 2)
        let enemy = Square(row: 0, column: 7)
        let enemyDestination = Square(row: 1, column: 7)
        let finish = Square(row: 2, column: 7)
        let puzzle = Puzzle(
            id: "reply",
            discipline: .chess,
            difficulty: 1,
            whiteToMove: true,
            position: PuzzlePosition(
                pieces: [origin: Piece(kind: .rook, isWhite: true), enemy: Piece(kind: .king, isWhite: false)],
                castlingRooks: [],
                enPassant: nil,
            ),
            solution: [
                PuzzleMove(routes: [[origin, destination]], promotion: nil),
                PuzzleMove(routes: [[enemy, enemyDestination]], promotion: nil),
                PuzzleMove(routes: [[destination, finish]], promotion: nil),
            ],
            objective: .completeLine,
            theme: .combination,
        )
        var session = PuzzleSession(puzzle: puzzle)

        // When
        let acceptedOrigin = session.tap(origin)
        #expect(acceptedOrigin)
        let acceptedDestination = session.tap(destination)
        #expect(acceptedDestination)

        // Then
        #expect(session.pieces[enemy] == nil)
        #expect(session.pieces[enemyDestination]?.kind == .king)
        #expect(session.playerMoveNumber == 2)
        #expect(session.remainingPlayerMoves == 1)
        #expect(session.selected == nil)
        #expect(session.expectedPath == [destination, finish])
    }
}
