// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import Domain
import Testing

struct TrainingSeriesRecommendationTests {
    @MainActor
    @Test
    func `a replaced series cannot overwrite the current run`() throws {
        // Given
        let runs = TrainingRuns()
        let reader: any TrainingRunsProviding = runs
        let series = try #require(TrainingSeries(
            discipline: .chess, themes: [.fork], length: 5, difficulty: .standard,
        ))
        var first = TrainingSeriesRun(series: series)
        runs.start(first)
        first.advance(puzzle("first"), outcome: .independent, mistakes: 0)
        runs.update(first)
        #expect(reader.current[.chess]?.entries.count == 1)
        let replacement = TrainingSeriesRun(series: series)

        // When
        runs.start(replacement)
        runs.update(first)

        // Then
        #expect(reader.current[.chess]?.id == replacement.id)
        #expect(reader.current[.chess]?.entries.isEmpty == true)
        runs.clear(in: .chess)
        runs.update(replacement)
        #expect(reader.current[.chess] == nil)
    }

    @Test
    func `a harder replacement can reuse earlier puzzles only outside the current series`() throws {
        // Given
        let series = try #require(TrainingSeries(
            discipline: .chess, themes: [.fork], length: 5, difficulty: .standard,
        ))
        var run = TrainingSeriesRun(series: series)
        run.advance(puzzle("taken"), outcome: .independent, mistakes: 0)
        run.increaseDifficulty(replacing: puzzle("current"))

        // When
        let plan = run.recommendation(after: [], completed: ["taken", "previous"])
        let harder = PuzzleCandidate(id: "harder", rating: plan.target + 300, theme: .fork)
        let candidates = [
            PuzzleCandidate(id: "taken", rating: plan.target, theme: .fork),
            PuzzleCandidate(id: "other", rating: plan.target, theme: .pin),
            PuzzleCandidate(id: "easy", rating: 800, theme: .fork),
            harder,
        ]

        // Then
        #expect(plan.exclusionSets == [["taken", "previous", "current"], ["taken", "current"], ["taken"]])
        #expect(plan.target > 800)
        #expect(plan.select(from: candidates, excluding: ["taken"]) == harder)
    }

    @Test
    func `a replay cannot replace the first solution or credit it twice`() throws {
        // Given
        let runs = TrainingRuns()
        let series = try #require(TrainingSeries(
            discipline: .chess, themes: [.fork], length: 5, difficulty: .standard,
        ))
        var selection = runs.beginPractice(.series(TrainingSeriesRun(series: series)))
        let first = TrainingAttemptResult(outcome: .hinted, mistakeCount: 2, date: .now)
        let replay = TrainingAttemptResult(outcome: .independent, mistakeCount: 0, date: .now)

        // When
        let saved = selection.solved(first)
        let repeated = selection.solved(replay)
        let finished = runs.advance(&selection, action: .next, puzzle: puzzle("first"), mistakes: 0)

        // Then
        #expect(saved?.outcome == .hinted)
        #expect(repeated == nil)
        #expect(!finished)
        let run = try #require(selection.run(in: runs.current))
        #expect(run.entries.map(\.outcome) == [.hinted])
        #expect(run.entries.first?.mistakes == 2)
        let next = selection.solved(replay)
        #expect(next?.outcome == .independent)
    }

    @Test
    func `a finished series restarts and a review requires replacement`() throws {
        // Given
        let series = try #require(TrainingSeries(
            discipline: .chess, themes: [.fork], length: 5, difficulty: .standard,
        ))
        var run = TrainingSeriesRun(series: series)
        let initial = series.launch(current: run)

        // When
        for index in 0..<series.length {
            run.advance(puzzle(String(index)), outcome: .hinted, mistakes: 0)
        }
        let review = try #require(run.makeReview())

        // Then
        #expect(initial == .resume)
        #expect(series.launch(current: run) == .start)
        #expect(series.launch(current: review) == .replace)
    }

    @Test
    func `available lengths account for uneven distribution across themes`() {
        // Given
        var draft = SeriesDraft(discipline: .chess, previous: nil)
        let inventory = TrainingInventory(counts: [.fork: 3, .pin: 2], isPartial: false)

        // When
        draft.refresh(in: inventory)
        draft.selectLength(10, in: inventory)

        // Then
        #expect(draft.availableLengths(in: inventory) == [5])
        #expect(draft.configuration(in: inventory)?.length == 5)
    }

    @Test
    func `a series keeps the starting level of each theme and ignores results from this run`() throws {
        // Given
        let series = try #require(TrainingSeries(
            discipline: .chess, themes: [.fork, .mate], length: 5, difficulty: .standard,
        ))
        var run = TrainingSeriesRun(series: series)
        let history = [
            TrainingAttempt(puzzleID: "old", rating: 770, theme: .mate, outcome: .independent, mistakeCount: 0),
            TrainingAttempt(puzzleID: "new", rating: 820, theme: .fork, outcome: .independent, mistakeCount: 0),
        ]

        // When
        let fork = run.recommendation(after: Array(history.prefix(1)), completed: [])
        run.advance(puzzle("new"), outcome: .independent, mistakes: 0)
        let mate = run.recommendation(after: history, completed: [])
        let sameTheme = TrainingSeriesRecommendation(
            series: series, theme: .fork, taken: ["new"], replacement: nil, attempts: history, completed: [],
        )

        // Then
        #expect(fork.target == 720)
        #expect(mate.target == 770)
        #expect(sameTheme.target == 720)
    }

    private func puzzle(_ id: Puzzle.ID) -> Puzzle {
        Puzzle(
            id: id,
            discipline: .chess,
            difficulty: 800,
            whiteToMove: true,
            position: PuzzlePosition(pieces: [:], castlingRooks: [], enPassant: nil),
            solution: [],
            objective: .completeLine,
            theme: .fork,
        )
    }
}
