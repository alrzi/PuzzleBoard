// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import Domain
import Testing

@Suite("Adaptive training plan")
struct AdaptiveTrainingPlanTests {
    @Test
    func `only chess supports easier examples`() {
        // Given
        let disciplines = Discipline.allCases

        // When
        let supported = disciplines.filter(\.supportsEasierExample)

        // Then
        #expect(supported == [.chess])
    }

    @Test
    func `each discipline offers a clear opening followed by a genuine choice`() {
        // Given
        let openings: [(Discipline, Puzzle.ID, Puzzle.ID)] = [
            (.chess, "O07cs", "0zPVB"),
            (.russian, "russian-course-1", "russian-course-57"),
            (.international, "international-course-1", "international-course-85"),
        ]
        for (discipline, opening, decision) in openings {
            // When
            let first = TrainingRecommendation(discipline: discipline, attempts: [], difficulty: .standard, theme: nil)
            let history = [attempt(opening, .capture, .independent, 700)]
            let second = TrainingRecommendation(
                discipline: discipline,
                attempts: history,
                difficulty: .standard,
                theme: nil,
            )

            // Then
            #expect(first.introduction == opening)
            #expect(second.introduction == decision)
        }
    }

    @Test
    func `a trial is earned and confirmed within one chess theme`() {
        // Given
        let history = [
            attempt("a", .mate, .independent, 720),
            attempt("b", .fork, .independent, 720),
            attempt("c", .mate, .independent, 720),
            attempt("d", .pin, .independent, 720),
        ]
        let ready = history + [attempt("e", .mate, .independent, 720)]

        // When
        let trial = recommendation(ready, .standard)
        let solved = ready + [attempt("trial", .mate, .independent, 770)]

        // Then
        #expect(recommendation(history, .standard).searchRatings == [720])
        #expect(trial.searchRatings == [720, 770])
        #expect(level(ready, .mate).rating == 720)
        #expect(level(solved, .mate).rating == 770)
        #expect(level(solved, .fork).rating == 720)
        #expect(!level(solved, .fork).isReadyForTrial)
        #expect(!level(ready + [attempt("trial", .mate, .revealed, 770)], .mate).isReadyForTrial)
        #expect(!level(ready + [attempt("trial", .mate, .skipped, 770)], .mate).isReadyForTrial)
    }

    @Test
    func `two reveals lower only the affected chess theme`() {
        // Given
        let history = [attempt("fork", .fork, .revealed, 720), attempt("pin", .pin, .revealed, 720)]

        // When
        let second = history + [attempt("fork2", .fork, .revealed, 720)]

        // Then
        #expect(level(history, .fork).rating == 720)
        #expect(level(second, .fork).rating == 670)
        #expect(level(second, .pin).rating == 720)
        #expect(level([attempt("s", .fork, .skipped, 720)], .fork).rating == 720)
    }

    @Test(arguments: [TrainingOutcome.independent, .hinted, .revealed, .skipped])
    func `repeated mistakes interrupt progress and ease the affected theme`(outcome: TrainingOutcome) {
        // Given
        let history = [
            attempt("a", .mate, .independent, 720),
            attempt("b", .mate, .independent, 720),
            TrainingAttempt(puzzleID: "c", rating: 720, theme: .mate, outcome: outcome, mistakeCount: 3),
        ]

        // When
        let next = recommendation(history, .standard)
        let options = [candidate("easy", .mate, 670), candidate("other", .fork, 720)]

        // Then
        #expect(!level(history, .mate).isReadyForTrial)
        #expect(next.select(from: options)?.id == "easy")
        #expect(next.searchRatings == [670, 720])
        #expect(recommendation(history, .harder).searchRatings == [770])
        #expect(recommendation(history + [attempt("d", .mate, .independent, 670)], .standard).searchRatings == [720])
    }

    @Test
    func `a difficult theme returns with an easier example after two other positions`() {
        // Given
        let base = 720
        let history = [attempt("hard", .fork, .revealed, base)]
        let others = [
            attempt("a", .attack, .independent, base),
            attempt("b", .pin, .independent, base),
        ]
        let candidates = [
            candidate("old idea", .fork, base),
            candidate("easier fork", .fork, base - 50),
            candidate("other", .attack, base),
        ]

        // When
        let immediate = recommendation(history, .standard).select(from: candidates)
        let delayed = recommendation(history + others, .standard).select(from: candidates)

        // Then
        #expect(immediate?.id == "other")
        #expect(delayed?.id == "easier fork")
    }

    @Test
    func `difficulty requests change the position independently of promotion evidence`() {
        // Given
        let base = 720
        let skipped = [attempt("first", .mate, .skipped, base)]
        let challenging = 770

        // When
        let harderAgain = recommendation(
            skipped + [attempt("second", .fork, .skipped, challenging)],
            .harder,
        )

        // Then
        #expect(recommendation(skipped, .harder).searchRatings == [challenging])
        #expect(harderAgain.searchRatings == [820])
        #expect(recommendation(skipped, .easier).searchRatings == [670])
    }

    @Test
    func `free practice keeps the requested theme and resumes independently of candidate order`() {
        // Given
        let plan = TrainingRecommendation(discipline: .chess, attempts: [], difficulty: .harder, theme: .pin)
        let options = [
            candidate("A", .pin, 770),
            candidate("B", .pin, 770),
        ]

        // When
        let first = plan.select(from: options + [candidate("other", .mate, 770)])
        let reopened = plan.select(from: Array(options.reversed()))

        // Then
        #expect(plan.introduction == nil)
        #expect(first?.theme == .pin)
        #expect(first?.id == reopened?.id)
        #expect(plan.select(from: [candidate("other", .mate, 770)]) == nil)
    }

    @Test
    func `a fresh theme cannot make a requested harder puzzle easier than the last one`() {
        // Given
        let base = 720
        let history = [attempt("previous", .fork, .skipped, base)]
        let plan = recommendation(history, .harder)
        let options = [
            candidate("new theme", .mate, base - 1),
            candidate("harder fork", .fork, 770),
        ]

        // When
        let next = plan.select(from: options)

        // Then
        #expect(next?.id == "harder fork")
    }

    @Test
    func `the origin hint leads to a gentler review than revealing the whole move`() {
        // Given
        let base = 720
        let others = [
            attempt("a", .mate, .independent, base),
            attempt("b", .pin, .independent, base),
        ]
        let hinted = [attempt("h", .fork, .hinted, base)] + others
        let revealed = [attempt("r", .fork, .revealed, base)] + others

        // When
        let afterHint = recommendation(hinted, .standard).searchRatings
        let afterReveal = recommendation(revealed, .standard).searchRatings

        // Then
        #expect(afterHint == [695, 720])
        #expect(afterReveal == [670, 720])
    }

    @Test
    func `a requested challenge cannot jump more than one chess step after a skip`() {
        // Given
        let skipped = [attempt("starter", .fork, .skipped, 720), attempt("first trial", .fork, .skipped, 770)]

        // When
        let solved = skipped + [attempt("second trial", .fork, .independent, 820)]

        // Then
        #expect(level(solved, .fork).rating == 770)
        #expect(level(solved, .pin).rating == 720)
    }

    @Test
    func `origin hints never lower a chess theme level`() {
        // Given
        let base = 720
        let history = [TrainingTheme.mate, .fork, .pin].map { theme in
            attempt(theme.rawValue, theme, .hinted, base)
        }

        // When
        let ratings = history.map { level(history, $0.theme).rating }

        // Then
        #expect(ratings == [base, base, base])
    }

    @Test
    func `an unavailable easier version of a difficult theme keeps practice near the current level`() {
        // Given
        let base = 720
        let history = [
            attempt("hard", .fork, .revealed, base),
            attempt("a", .attack, .independent, base),
            attempt("b", .pin, .independent, base),
        ]
        let options = [
            candidate("expert fork", .fork, base + 1000),
            candidate("right level", .mate, base),
        ]

        // When
        let selection = recommendation(history, .standard).select(from: options)

        // Then
        #expect(selection?.id == "right level")
    }

    @Test
    func `normal practice rotates within the current band when a different theme is far harder`() {
        // Given
        let base = 720
        let plan = recommendation([attempt("old", .fork, .independent, base)], .standard)
        let nearby = candidate("nearby", .fork, base + 1)
        let distant = candidate("distant", .mate, base + 150)

        // When
        let next = plan.select(from: [nearby, distant])

        // Then
        #expect(next?.id == nearby.id)
    }

    @Test
    func `mixed practice ranks each candidate against its own theme`() {
        // Given
        let history = [attempt("a", .mate, .independent, 770), attempt("b", .pin, .independent, 720)]
        let mixed = recommendation(history, .standard)
        let options = [
            candidate("old mate", .mate, 720),
            candidate("new mate", .mate, 770),
            candidate("high fork", .fork, 770),
        ]

        // When
        let match = mixed.select(from: options)
        let fork = TrainingRecommendation(discipline: .chess, attempts: history, difficulty: .standard, theme: .fork)

        // Then
        #expect(match?.id == "new mate")
        #expect(fork.searchRatings == [720])
        #expect(mixed.select(from: [options[2], candidate("normal", .fork, 720)])?.id == "normal")
    }

    @Test(arguments: [Discipline.russian, .international])
    func `draughts still requires evidence across themes and uses a shared step`(discipline: Discipline) {
        // Given
        let base = discipline == .russian ? 680 : 740
        let same = (0..<3).map { attempt(String($0), .capture, .independent, base) }
        let varied = same + [attempt("k", .kings, .independent, base)]
        let setbacks = [attempt("a", .capture, .revealed, base), attempt("b", .kings, .revealed, base)]

        // When
        let trial = TrainingLevel(discipline: discipline, theme: .capture, attempts: varied)
        let lower = TrainingLevel(discipline: discipline, theme: .kings, attempts: setbacks)

        // Then
        #expect(!TrainingLevel(discipline: discipline, theme: .capture, attempts: same).isReadyForTrial)
        #expect(trial.isReadyForTrial)
        #expect(trial.step == 90)
        #expect(lower.rating == base - 90)
    }

    @Test
    func `missing draughts review falls back to the closest shared rating`() {
        // Given
        let history = [
            attempt("a", .capture, .revealed, 680),
            attempt("b", .promotion, .independent, 680),
            attempt("c", .kings, .independent, 680),
        ]
        let plan = TrainingRecommendation(discipline: .russian, attempts: history, difficulty: .standard, theme: nil)
        let options = [candidate("close", .kings, 680), candidate("far", .safety, 710)]

        // When
        let next = plan.select(from: options)

        // Then
        #expect(plan.searchRatings == [590])
        #expect(next?.id == "close")
    }

    private func level(_ attempts: [TrainingAttempt], _ theme: TrainingTheme) -> TrainingLevel {
        TrainingLevel(discipline: .chess, theme: theme, attempts: attempts)
    }

    private func recommendation(
        _ attempts: [TrainingAttempt],
        _ difficulty: TrainingDifficulty,
    ) -> TrainingRecommendation {
        TrainingRecommendation(discipline: .chess, attempts: attempts, difficulty: difficulty, theme: nil)
    }

    private func attempt(
        _ id: Puzzle.ID,
        _ theme: TrainingTheme,
        _ outcome: TrainingOutcome,
        _ rating: Int,
    ) -> TrainingAttempt {
        TrainingAttempt(puzzleID: id, rating: rating, theme: theme, outcome: outcome, mistakeCount: 0)
    }

    private func candidate(_ id: Puzzle.ID, _ theme: TrainingTheme, _ rating: Int) -> PuzzleCandidate {
        PuzzleCandidate(id: id, rating: rating, theme: theme)
    }
}
