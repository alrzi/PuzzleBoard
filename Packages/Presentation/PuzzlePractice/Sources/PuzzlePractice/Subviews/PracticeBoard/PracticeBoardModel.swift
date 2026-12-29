// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import Domain
import Foundation
import Observation

@Observable
final class PracticeBoardModel {
    struct Display {
        let puzzle: Puzzle
        let session: PuzzleSession
        let hanging: Set<Square>
        let hint: BoardHint
        let acceptsMoves: Bool
        let replyStep: PuzzleReplyStep?
        let isComplete: Bool
        let promotionDestination: Square?
        let historyStepCount: Int
    }

    enum Event {
        case pieceSelected
        case activity(TrainingEvent.Action)
        case solved(mistakeCount: Int)
    }

    enum Input {
        case squareTapped(Square)
        case promotionSelected(ChessPromotion, at: Square)
        case promotionDismissed
        case replyLanded
        case historyStepTapped(PuzzleSession.HistoryStep)
    }

    private var replyIndex: Int?

    let puzzle: Puzzle
    private(set) var session: PuzzleSession
    private(set) var feedback = PracticeFeedback.initial
    private(set) var promotionDestination: Square?
    private(set) var historyStepCount = 0

    var isComplete: Bool {
        session.hasSolved && replyIndex == nil
    }

    var acceptsMoves: Bool {
        session.acceptsPlayerMoves && replyIndex == nil
    }

    var replyStep: PuzzleReplyStep? {
        replyIndex.map { session.replySteps[$0] }
    }

    var whiteToMove: Bool {
        replyIndex != nil || session.isOpponentTurn ? !puzzle.whiteToMove : puzzle.whiteToMove
    }

    var turnTitle: LocalizedStringResource {
        whiteToMove ? .whiteToMove : .blackToMove
    }

    var canBrowseMoveHistory: Bool {
        replyIndex == nil && promotionDestination == nil
    }

    var feedbackMessage: String {
        if let first = session.replySteps.first, replyIndex != nil || !session.isComplete {
            let path = [first.move.from] + session.replySteps.map(\.move.to)
            let route = path.map { BoardNotation.name(of: $0, in: puzzle.discipline) }.joined(separator: " → ")
            return String(localized: .opponentReply(route))
        }
        return feedback.message
    }

    var moveProgress: LocalizedStringResource? {
        session.playerMoveCount > 1 ? .moveProgress(session.playerMoveNumber, session.playerMoveCount) : nil
    }

    init(puzzle: Puzzle) {
        self.puzzle = puzzle
        session = PuzzleSession(puzzle: puzzle)
    }

    func display(hint: BoardHint, acceptsMoves: Bool, showsHanging: Bool) -> Display {
        Display(
            puzzle: puzzle,
            session: session,
            hanging: showsHanging && acceptsMoves ? session.hangingSquares : [],
            hint: hint,
            acceptsMoves: acceptsMoves,
            replyStep: replyStep,
            isComplete: isComplete,
            promotionDestination: promotionDestination,
            historyStepCount: historyStepCount,
        )
    }

    func handle(_ input: Input, acceptsMoves: Bool) -> [Event] {
        switch input {
        case let .squareTapped(square):
            guard acceptsMoves else {
                return []
            }
            if session.needsPromotion(to: square) {
                promotionDestination = square
                return []
            }
            var events = play(to: square, promotion: nil)
            if session.selected != nil {
                events.append(.pieceSelected)
            }
            return events

        case let .promotionSelected(promotion, square):
            promotionDestination = nil
            guard acceptsMoves, session.needsPromotion(to: square) else {
                return []
            }
            return play(to: square, promotion: promotion)

        case .promotionDismissed:
            promotionDestination = nil
            return []

        case .replyLanded:
            return replyLanded()

        case let .historyStepTapped(direction):
            return historyStepTapped(direction)
        }
    }

    func replayStarted() {
        session = PuzzleSession(puzzle: puzzle)
        feedback = .initial
        promotionDestination = nil
        replyIndex = nil
    }

    func hintShown() {
        session.clearSelection()
        switch feedback {
        case .selected, .incorrect: feedback = .initial
        default: break
        }
    }

    private func replyLanded() -> [Event] {
        guard let replyIndex else {
            return []
        }
        let next = replyIndex + 1
        self.replyIndex = next < session.replySteps.count ? next : nil
        return session.replyMove(at: replyIndex).map { [.activity(.move($0))] } ?? []
    }

    private func historyStepTapped(_ direction: PuzzleSession.HistoryStep) -> [Event] {
        guard canBrowseMoveHistory, session.step(direction) else {
            return []
        }
        historyStepCount += 1
        feedback = session.completion.map { completion in
            .complete(completion.message(in: puzzle.discipline, pieces: session.pieces))
        } ?? .initial
        return [.activity(.history(direction))]
    }

    private func play(to square: Square, promotion: ChessPromotion?) -> [Event] {
        var events: [Event] = []
        switch session.play(to: square, promotion: promotion) {
        case .ignored:
            feedback = .incorrect

        case .selected:
            feedback = session.selected == nil ? .initial : .selected

        case let .move(move):
            events.append(.activity(.move(move)))
            switch move.result {
            case .mistake:
                feedback = .incorrect

            case .jump:
                feedback = .jump

            case .correct:
                replyIndex = session.replySteps.isEmpty ? nil : 0
                if let completion = session.completion {
                    feedback = .complete(completion.message(in: puzzle.discipline, pieces: session.pieces))
                    events.append(.solved(mistakeCount: session.mistakeCount))
                }
                else {
                    feedback = .nextMove
                }

            case .reply, .replyJump:
                break
            }
        }
        return events
    }
}
