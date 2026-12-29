// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

struct TrainingLevel {
    private let perTheme: Bool
    private var cleanSolutions = 0
    private var cleanThemes: Set<TrainingTheme> = []
    private var firstSetback: TrainingTheme?
    private(set) var rating: Int
    let step: Int

    var isReadyForTrial: Bool {
        cleanSolutions >= 3 && (perTheme || cleanThemes.count >= 2)
    }

    init(discipline: Discipline, theme: TrainingTheme, attempts: [TrainingAttempt]) {
        perTheme = discipline == .chess
        step = Self.step(in: discipline)
        rating = switch discipline {
        case .chess: 720
        case .russian: 680
        case .international: 740
        }
        var previous: TrainingAttempt?
        for attempt in attempts where !perTheme || attempt.theme == theme {
            apply(attempt, after: previous)
            previous = attempt
        }
    }

    private mutating func apply(_ attempt: TrainingAttempt, after previous: TrainingAttempt?) {
        let trial = isReadyForTrial && attempt.rating >= rating + step / 2
        switch attempt.outcome {
        case .independent where attempt.hadRepeatedMistakes, .hinted:
            resetSuccesses()

        case .independent:
            firstSetback = nil
            if trial || attempt.rating >= rating + 3 * step / 4 {
                let requestedClimb = previous.map { $0.outcome == .skipped && attempt.rating > $0.rating } ?? false
                rating = requestedClimb && !perTheme ? attempt.rating : rating + step
                resetSuccesses()
            }
            else if attempt.rating >= rating - step {
                cleanSolutions += 1
                cleanThemes.insert(attempt.theme)
            }

        case .revealed:
            resetSuccesses()
            guard !trial, attempt.rating <= rating + step / 2 else {
                return
            }
            if let firstSetback, perTheme || firstSetback != attempt.theme {
                rating = max(300, rating - step)
                self.firstSetback = nil
            }
            else {
                firstSetback = attempt.theme
            }

        case .skipped:
            if trial || attempt.hadRepeatedMistakes {
                resetSuccesses()
            }
        }
    }

    private mutating func resetSuccesses() {
        cleanSolutions = 0
        cleanThemes = []
    }

    static func step(in discipline: Discipline) -> Int {
        discipline == .chess ? 50 : 90
    }
}
