// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public struct PuzzleSession: Sendable {
    public enum HistoryStep: Sendable {
        case backward
        case forward
    }

    private struct Snapshot {
        let position: PuzzlePosition
        let ply: Int
        let traveled: [Square]
        let selected: Square?
        let completion: PuzzleCompletion?
    }

    private enum Landing {
        case rejected
        case intermediate
        case complete
    }

    private let puzzle: Puzzle
    private var position: PuzzlePosition
    private var ply = 0
    private var traveled: [Square] = []
    private var past: [Snapshot] = []
    private var future: [Snapshot] = []

    private var snapshot: Snapshot {
        Snapshot(position: position, ply: ply, traveled: traveled, selected: selected, completion: completion)
    }

    public private(set) var replySteps: [PuzzleReplyStep] = []
    public private(set) var mistakeCount = 0
    public private(set) var selected: Square?
    public private(set) var completion: PuzzleCompletion?

    public var pieces: [Square: Piece] {
        position.pieces
    }

    /// Geometric coverage, including pinned defenders. The king is never a capture target.
    public var hangingSquares: Set<Square> {
        guard puzzle.discipline == .chess else {
            return []
        }
        return Set(position.pieces.compactMap { square, piece in
            guard piece.kind != .king,
                  position.isAttacked(square, byWhite: !piece.isWhite),
                  !position.isAttacked(square, byWhite: piece.isWhite)
            else {
                return nil
            }
            return square
        })
    }

    public var isComplete: Bool {
        ply >= puzzle.solution.count
    }

    public var hasSolved: Bool {
        isComplete || future.first?.completion != nil
    }

    public var isOpponentTurn: Bool {
        !isComplete && !ply.isMultiple(of: 2)
    }

    public var acceptsPlayerMoves: Bool {
        !hasSolved && !isOpponentTurn
    }

    public var canStepBackward: Bool {
        !past.isEmpty
    }

    public var canStepForward: Bool {
        !future.isEmpty
    }

    public var playerMoveNumber: Int {
        min(ply / 2 + 1, playerMoveCount)
    }

    public var playerMoveCount: Int {
        (puzzle.solution.count + 1) / 2
    }

    public var remainingPlayerMoves: Int {
        playerMoveCount - (ply + 1) / 2
    }

    public var expectedPromotion: ChessPromotion? {
        isComplete || isOpponentTurn ? nil : puzzle.solution[ply].promotion
    }

    public var expectedPath: [Square] {
        guard !isComplete, !isOpponentTurn,
              let route = puzzle.solution[ply].routes.first(where: { $0.starts(with: traveled) })
        else {
            return []
        }
        return Array(route.dropFirst(max(traveled.count - 1, 0)))
    }

    public init(puzzle: Puzzle) {
        self.puzzle = puzzle
        position = puzzle.initialPosition
    }

    public func needsPromotion(to square: Square) -> Bool {
        guard puzzle.discipline == .chess, acceptsPlayerMoves, let selected,
              pieces[selected]?.kind == .pawn, square.row == (puzzle.whiteToMove ? 0 : 7)
        else {
            return false
        }
        var next = position
        return next.advanceChess(from: selected, to: square, promotion: .queen)
    }

    public mutating func clearSelection() {
        selected = nil
    }

    @discardableResult
    public mutating func tap(_ square: Square) -> Bool {
        tap(square, promotion: nil)
    }

    @discardableResult
    public mutating func tap(_ square: Square, promotion: ChessPromotion?) -> Bool {
        guard acceptsPlayerMoves else {
            return false
        }
        replySteps = []
        let resumesCapture = selected == nil && traveled.last == square
        if pieces[square]?.isWhite == puzzle.whiteToMove, traveled.isEmpty || resumesCapture {
            selected = square
            return true
        }
        // A capture in progress must continue from its last landing even after deselection.
        guard let origin = selected ?? traveled.last else {
            return false
        }
        let path = (traveled.isEmpty ? [origin] : traveled) + [square]
        var next = position
        switch advance(&next, along: path, from: origin, to: square, promotion: promotion) {
        case .rejected:
            mistakeCount += 1
            return false

        case .complete:
            guard finishPlayerMove(at: &next, path: path) else {
                return false
            }

        case .intermediate:
            past.append(snapshot)
            traveled = path
            selected = square
        }
        future.removeAll()
        position = next
        return true
    }

    @discardableResult
    public mutating func step(_ direction: HistoryStep) -> Bool {
        let current = snapshot
        let target: Snapshot
        switch direction {
        case .backward:
            guard let previous = past.popLast() else {
                return false
            }
            future.append(current)
            target = previous

        case .forward:
            guard let next = future.popLast() else {
                return false
            }
            past.append(current)
            target = next
        }

        position = target.position
        ply = target.ply
        traveled = target.traveled
        selected = target.selected
        completion = target.completion
        replySteps = []
        return true
    }

    private mutating func finishPlayerMove(at next: inout PuzzlePosition, path: [Square]) -> Bool {
        let beforeReply = Snapshot(position: next, ply: ply + 1, traveled: [], selected: nil, completion: nil)
        guard let reply = applyReply(to: &next) else {
            return false
        }
        past.append(snapshot)
        if !reply.isEmpty {
            past.append(beforeReply)
        }
        replySteps = reply
        traveled = []
        selected = nil
        ply = min(ply + 2, puzzle.solution.count)
        if isComplete {
            completion = PuzzleCompletion(puzzle: puzzle, position: next, path: path)
        }
        return true
    }

    private func advance(
        _ next: inout PuzzlePosition,
        along path: [Square],
        from: Square,
        to: Square,
        promotion: ChessPromotion?,
    ) -> Landing {
        let move = puzzle.solution[ply]
        if let route = move.routes.first(where: { $0.starts(with: path) }), move.promotion == promotion {
            let ending = route.count == path.count
            guard next.advance(from: from, to: to, in: puzzle.discipline, ending: ending, promotingTo: promotion) else {
                return .rejected
            }
            return ending ? .complete : .intermediate
        }

        // Lichess also accepts any legal mating move on the final ply of a mate puzzle.
        guard puzzle.discipline == .chess, case .checkmate = puzzle.objective, ply == puzzle.solution.count - 1,
              next.advanceChess(from: from, to: to, promotion: promotion),
              next.isMate(againstWhite: !puzzle.whiteToMove)
        else {
            return .rejected
        }
        return .complete
    }

    private func applyReply(to next: inout PuzzlePosition) -> [PuzzleReplyStep]? {
        let replyIndex = ply + 1
        guard replyIndex < puzzle.solution.count else {
            return []
        }
        guard let route = puzzle.solution[replyIndex].routes.first, let start = route.first, route.count >= 2,
              next.pieces[start]?.isWhite == !puzzle.whiteToMove
        else {
            return nil
        }
        var reply: [PuzzleReplyStep] = []
        for index in 1..<route.count {
            let step = PuzzleReplyStep(pieces: next.pieces, from: route[index - 1], to: route[index])
            guard next.advance(
                from: route[index - 1],
                to: route[index],
                in: puzzle.discipline,
                ending: index == route.count - 1,
                promotingTo: puzzle.solution[replyIndex].promotion,
            )
            else {
                return nil
            }
            reply.append(step)
        }
        return reply
    }
}

public extension PuzzleSession {
    enum Input {
        case ignored
        case selected
        case move(TrainingEvent.Move)
    }

    /// Capture the actual move, including alternative routes and failed promotions.
    mutating func play(to square: Square, promotion: ChessPromotion?) -> Input {
        let number = playerMoveNumber
        let origin = selected ?? traveled.last
        let piece = origin.flatMap { position.pieces[$0] }
        let mistakes = mistakeCount
        let previousPly = ply
        let landings = traveled.count
        let accepted = tap(square, promotion: promotion)
        let result: TrainingEvent.Move.Result
        if mistakeCount > mistakes {
            result = .mistake
        }
        else if ply != previousPly {
            result = .correct
        }
        else if traveled.count > landings {
            result = .jump
        }
        else {
            return accepted ? .selected : .ignored
        }
        guard let origin, let piece else {
            return .ignored
        }
        return .move(TrainingEvent.Move(
            number: number, from: origin, to: square, piece: piece.kind, promotion: promotion, result: result,
        ))
    }

    func replyMove(at index: Int) -> TrainingEvent.Move? {
        guard replySteps.indices.contains(index), ply > 0 else {
            return nil
        }
        let step = replySteps[index]
        guard let piece = step.pieces[step.move.from] else {
            return nil
        }
        let last = index == replySteps.count - 1
        return TrainingEvent.Move(
            number: ply / 2,
            from: step.move.from,
            to: step.move.to,
            piece: piece.kind,
            promotion: last ? puzzle.solution[ply - 1].promotion : nil,
            result: last ? .reply : .replyJump,
        )
    }
}
