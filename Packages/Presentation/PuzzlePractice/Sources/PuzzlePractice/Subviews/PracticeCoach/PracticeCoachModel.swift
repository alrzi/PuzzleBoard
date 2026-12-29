// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import Domain
import Foundation
import Observation

@Observable
final class PracticeCoachModel {
    private let hintClock: any Clock<Duration>
    private let discipline: Discipline
    private var assistedMode = CoachMode.off
    private var hintTimer: Task<Void, Never>?

    var showsHanging = false
    private(set) var solveOutcome = TrainingOutcome.independent

    var mode: CoachMode {
        hintTimer == nil ? .off : assistedMode
    }

    var actionTitle: LocalizedStringResource {
        mode.actionTitle
    }

    var compactActionTitle: LocalizedStringResource {
        mode.compactActionTitle
    }

    init(discipline: Discipline, clock: any Clock<Duration>) {
        hintClock = clock
        self.discipline = discipline
    }

    func hint(for session: PuzzleSession) -> BoardHint {
        if let completion = session.completion {
            return completion.resultHint
        }
        return mode.hint(for: session.expectedPath)
    }

    func description(of hint: BoardHint, promotion: ChessPromotion?) -> String? {
        hint.description(in: discipline, promotion: promotion)
    }

    func hintTapped() {
        switch mode {
        case .off: setMode(.origin)
        case .origin: setMode(.route)
        case .route: clearHint()
        }
    }

    func hideHintTapped() {
        clearHint()
    }

    func activityRecorded(_ action: TrainingEvent.Action) {
        switch action {
        case let .move(move) where move.result == .correct: clearHint()
        case .history: clearHint()
        default: break
        }
    }

    func clearHint() {
        setMode(.off)
    }

    func puzzleStarted() {
        showsHanging = false
        clearHint()
        solveOutcome = .independent
    }

    private func setMode(_ mode: CoachMode) {
        hintTimer?.cancel()
        assistedMode = mode
        guard mode != .off else {
            hintTimer = nil
            return
        }
        if mode == .route {
            solveOutcome = .revealed
        }
        else if solveOutcome == .independent {
            solveOutcome = .hinted
        }
        startHintTimer(using: hintClock)
    }

    private func startHintTimer(using clock: some Clock<Duration>) {
        let deadline = clock.now.advanced(by: .seconds(3))
        hintTimer = Task { [weak self] in
            try? await clock.sleep(until: deadline, tolerance: nil)
            if !Task.isCancelled {
                self?.hintTimer = nil
            }
        }
    }
}

private extension CoachMode {
    var actionTitle: LocalizedStringResource {
        switch self {
        case .off: .hint
        case .origin: .showTheMove
        case .route: .hideHint
        }
    }

    var compactActionTitle: LocalizedStringResource {
        switch self {
        case .off: .hint
        case .origin: .showMove
        case .route: .hide
        }
    }

    func hint(for path: [Square]) -> BoardHint {
        guard let source = path.first else {
            return .hidden
        }
        switch self {
        case .off: return .hidden
        case .origin: return .origin(source)
        case .route: return .route(path)
        }
    }
}

private extension PuzzleCompletion {
    var resultHint: BoardHint {
        if case let .checkmate(mate) = reason {
            return .result(mate.king)
        }
        return .result(end)
    }
}

private extension BoardHint {
    func description(in discipline: Discipline, promotion: ChessPromotion?) -> String? {
        switch self {
        case .hidden, .result:
            return nil

        case let .origin(square):
            let start = BoardNotation.name(of: square, in: discipline)
            return String(localized: .hintStart(start))

        case let .route(path):
            let names = path.map { BoardNotation.name(of: $0, in: discipline) }
            let route = names.joined(separator: " → ")
            if let promotion {
                return String(localized: .promotionHint(route, String(localized: promotion.name)))
            }
            return route
        }
    }
}
