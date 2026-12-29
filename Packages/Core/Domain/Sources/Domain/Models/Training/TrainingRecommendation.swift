// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

struct TrainingRecommendation {
    private struct CandidatePriority: Comparable {
        let score: Int
        let fingerprint: UInt64
        let puzzleID: Puzzle.ID

        static func < (lhs: Self, rhs: Self) -> Bool {
            (lhs.score, lhs.fingerprint, lhs.puzzleID) < (rhs.score, rhs.fingerprint, rhs.puzzleID)
        }
    }

    private struct Band {
        let target: Int
        let preferred: ClosedRange<Int>

        init(level: TrainingLevel, difficulty: TrainingDifficulty, previous: Int?) {
            switch difficulty {
            case .standard:
                target = level.rating + (level.isReadyForTrial ? level.step : 0)
                preferred = (target - level.step / 2)...(target + level.step / 2)

            case .easier:
                let ceiling = min(level.rating, previous ?? level.rating)
                target = max(300, ceiling - level.step)
                preferred = 0...max(0, ceiling - 1)

            case .harder:
                let floor = max(level.rating, previous ?? level.rating)
                target = floor + level.step
                preferred = (floor + 1)...Int.max
            }
        }
    }

    private struct Review {
        let theme: TrainingTheme
        let target: Int
        let ceiling: Int
        let sharedFallback: Int?
    }

    private let bands: [TrainingTheme: Band]
    private let review: Review?
    private let recentThemes: [TrainingTheme]
    private let seed: UInt64
    private let step: Int
    let introduction: Puzzle.ID?

    var searchRatings: [Int] {
        if let review, review.sharedFallback != nil {
            return [review.target]
        }
        var ratings = Set(bands.values.map(\.target))
        if let review {
            ratings.insert(review.target)
        }
        return ratings.sorted()
    }

    init(discipline: Discipline, attempts: [TrainingAttempt], difficulty: TrainingDifficulty, theme: TrainingTheme?) {
        let recent = Array(attempts.suffix(8))
        let last = discipline == .chess && theme != nil ? attempts.last { $0.theme == theme } : attempts.last
        let ease = difficulty == .standard && last?.hadRepeatedMistakes == true
        let automatic = difficulty == .standard && theme == nil
        let retry = automatic ? Self.delayedReview(in: recent) : nil
        recentThemes = recent.suffix(3).reversed().map(\.theme)
        seed = Self.fingerprint(attempts.last?.puzzleID ?? discipline.rawValue, seed: UInt64(attempts.count))
        introduction = automatic && !ease ? Self.introduction(in: discipline, after: attempts) : nil

        let themes = theme.map { [$0] } ?? TrainingTheme.available(in: discipline)
        var topicBands: [TrainingTheme: Band] = [:]
        var pendingReview: Review?
        var shared: TrainingLevel?
        for topic in themes {
            let level = shared ?? TrainingLevel(discipline: discipline, theme: topic, attempts: attempts)
            if discipline != .chess {
                shared = level
            }
            let easier = ease && (discipline != .chess || topic == last?.theme)
            let band = Band(level: level, difficulty: easier ? .easier : difficulty, previous: last?.rating)
            topicBands[topic] = band
            if automatic, easier, discipline == .chess, let last {
                pendingReview = Review(theme: topic, target: band.target, ceiling: last.rating, sharedFallback: nil)
            }
            else if !ease, let retry, retry.theme == topic, !level.isReadyForTrial {
                let reduction = retry.outcome == .revealed ? level.step : level.step / 2
                let target = max(300, min(level.rating, retry.rating) - reduction)
                pendingReview = Review(
                    theme: topic,
                    target: target,
                    ceiling: retry.rating,
                    sharedFallback: shared?.rating,
                )
            }
        }
        bands = topicBands
        review = pendingReview
        step = TrainingLevel.step(in: discipline)
    }

    func select(from candidates: [PuzzleCandidate]) -> PuzzleCandidate? {
        if let review {
            let related = candidates.filter { candidate in
                candidate.theme == review.theme && candidate.rating < review.ceiling
                    && abs(candidate.rating - review.target) <= step
            }
            if !related.isEmpty {
                return nearest(in: related, target: review.target)
            }
            if let fallback = review.sharedFallback {
                return nearest(in: candidates, target: fallback)
            }
        }
        let eligible = candidates.filter { bands[$0.theme] != nil }
        let preferred = eligible.filter { bands[$0.theme]?.preferred.contains($0.rating) == true }
        return nearest(in: preferred.isEmpty ? eligible : preferred, target: nil)
    }

    private func nearest(in candidates: [PuzzleCandidate], target: Int?) -> PuzzleCandidate? {
        candidates.min { lhs, rhs in
            priority(of: lhs, target: target) < priority(of: rhs, target: target)
        }
    }

    private func priority(of candidate: PuzzleCandidate, target: Int?) -> CandidatePriority {
        let distance = abs(candidate.rating - (target ?? bands[candidate.theme]?.target ?? candidate.rating))
        let recency = recentThemes.firstIndex(of: candidate.theme).map { 3 - $0 } ?? 0
        let score = distance + (target == nil && bands.count > 1 ? recency * step / 2 : 0)
        return CandidatePriority(
            score: score,
            fingerprint: Self.fingerprint(candidate.id, seed: seed),
            puzzleID: candidate.id,
        )
    }

    private static func delayedReview(in recent: [TrainingAttempt]) -> TrainingAttempt? {
        var seen: Set<TrainingTheme> = []
        for (distance, attempt) in recent.reversed().enumerated() {
            let assisted = attempt.outcome == .hinted || attempt.outcome == .revealed
            if seen.insert(attempt.theme).inserted, distance >= 2, assisted {
                return attempt
            }
        }
        return nil
    }

    private static func introduction(in discipline: Discipline, after attempts: [TrainingAttempt]) -> Puzzle.ID? {
        let opening: Puzzle.ID
        let decision: Puzzle.ID
        switch discipline {
        case .chess:
            opening = "O07cs"
            decision = "0zPVB"

        case .russian:
            opening = "russian-course-1"
            decision = "russian-course-57"

        case .international:
            opening = "international-course-1"
            decision = "international-course-85"
        }
        if attempts.isEmpty {
            return opening
        }
        return attempts.count == 1 && attempts.first?.puzzleID == opening ? decision : nil
    }

    /// FNV-1a gives equally ranked puzzles a reproducible order across process launches.
    private static func fingerprint(_ text: String, seed: UInt64) -> UInt64 {
        text.utf8.reduce(14_695_981_039_346_656_037 ^ seed) { ($0 ^ UInt64($1)) &* 1_099_511_628_211 }
    }
}
