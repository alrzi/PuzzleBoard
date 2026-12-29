// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

/// A visit may include several runs. An unfinished run can continue on the next visit.
public struct TrainingSession: Identifiable {
    private enum Visibility {
        case active
        case paused
        case exited
    }

    private enum Phase {
        case thinking
        case waitingForReply
        case finished
    }

    private struct Round {
        let run: TrainingEvent.Run
        var last: ContinuousClock.Instant
        var active = Duration.zero
        var decisionStart = Duration.zero
        var mistakes = 0
        var phase = Phase.thinking

        mutating func record(_ result: TrainingEvent.Move.Result) -> Duration? {
            switch result {
            case .correct, .mistake:
                let thinking = active - decisionStart
                decisionStart = active
                if result == .mistake {
                    mistakes += 1
                    phase = .thinking
                }
                else {
                    phase = .waitingForReply
                }
                return thinking

            case .reply:
                if phase == .waitingForReply {
                    phase = .thinking
                }

            case .jump, .replyJump:
                break
            }
            return nil
        }
    }

    private var elapsed = Duration.zero
    private var round: Round?
    private var visibility = Visibility.active

    public private(set) var id = UUID()

    public init() {}

    public mutating func start(_ puzzle: Puzzle, difficulty: TrainingDifficulty, replay: Bool) -> TrainingEvent {
        let run = TrainingEvent.Run(puzzle: puzzle, difficulty: difficulty, replay: replay)
        let current = Round(run: run, last: .now)
        round = current
        return event(.started, in: current, thinking: nil)
    }

    public mutating func record(_ action: TrainingEvent.Action) -> TrainingEvent? {
        record(action, at: .now)
    }

    mutating func record(_ action: TrainingEvent.Action, at instant: ContinuousClock.Instant) -> TrainingEvent? {
        let wasActive = visibility == .active
        guard updateVisibility(for: action), var current = round else {
            return nil
        }
        if wasActive, current.phase == .thinking {
            let interval = max(.zero, current.last.duration(to: instant))
            current.active += interval
            elapsed += interval
        }
        current.last = instant
        var thinking: Duration?
        switch action {
        case .started:
            return nil

        case let .move(move):
            thinking = current.record(move.result)

        case .solved, .skipped:
            guard current.phase != .finished else {
                return nil
            }
            current.phase = .finished

        default:
            break
        }
        round = current
        return event(action, in: current, thinking: thinking)
    }

    private mutating func updateVisibility(for action: TrainingEvent.Action) -> Bool {
        switch action {
        case .paused:
            guard visibility == .active else {
                return false
            }
            visibility = .paused

        case .exited:
            guard visibility != .exited else {
                return false
            }
            visibility = .exited

        case .resumed:
            guard visibility != .active else {
                return false
            }
            if visibility == .exited {
                id = UUID()
                elapsed = .zero
            }
            visibility = .active

        default:
            break
        }
        return true
    }

    private func event(_ action: TrainingEvent.Action, in current: Round, thinking: Duration?) -> TrainingEvent {
        TrainingEvent(
            sessionID: id,
            run: current.run,
            action: action,
            date: .now,
            activeSeconds: current.active / .seconds(1),
            sessionSeconds: elapsed / .seconds(1),
            thinkingSeconds: thinking.map { $0 / .seconds(1) },
            mistakes: current.mistakes,
        )
    }
}
