// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
@testable import PuzzlePractice
import SwiftUI
import Testing

@Suite("Keeping the practice title height")
struct PracticeTitleLayoutTests {
    @Test(arguments: [
        (TrainingTheme.fork, "Вилка", "Fork"),
        (.pin, "Связка", "Pin"),
        (.mate, "Мат", "Checkmate"),
        (.attack, "Атака", "Attack"),
        (.defense, "Защита", "Defense"),
        (.combination, "Комбинация", "Combination"),
        (.endgame, "Эндшпиль", "Endgame"),
        (.promotion, "Превращение", "Promotion"),
    ])
    func `chess shows only the theme`(theme: TrainingTheme, russian: String, english: String) {
        // Given
        let task = puzzle(objective: .winning, theme: theme)
        let other = puzzle(objective: .advantage, theme: theme)

        // When
        let ru = Locale(identifier: "ru")
        let en = Locale(identifier: "en")

        // Then
        #expect(task.practiceTitle(in: ru) == russian)
        #expect(other.practiceTitle(in: ru) == russian)
        #expect(task.practiceTitle(in: en) == english)
    }

    @Test(arguments: [DynamicTypeSize.large, .xxLarge], [CGFloat(200), 245])
    func `chess themes reserve the same space above the board`(size: DynamicTypeSize, width: CGFloat) {
        // Given
        let short = puzzle(objective: .checkmate(moves: 1), theme: .mate)
        let long = puzzle(objective: .winning, theme: .combination)
        let bounds = CGSize(width: width, height: 1000)

        // When
        let shortHeader = height(for: short, in: bounds, size: size, reservesSpace: true, whiteToMove: false, run: nil)
        let longHeader = height(for: long, in: bounds, size: size, reservesSpace: true, whiteToMove: false, run: nil)
        let shortNatural = height(
            for: short,
            in: bounds,
            size: size,
            reservesSpace: false,
            whiteToMove: false,
            run: nil,
        )
        let longNatural = height(for: long, in: bounds, size: size, reservesSpace: false, whiteToMove: false, run: nil)
        let whiteHeader = height(for: short, in: bounds, size: size, reservesSpace: true, whiteToMove: true, run: nil)

        // Then
        #expect(shortNatural <= shortHeader)
        #expect(longNatural <= longHeader)
        #expect(shortHeader > 0)
        #expect(shortHeader == longHeader)
        #expect(shortHeader == whiteHeader)
    }

    @Test(arguments: TrainingTheme.available(in: .chess))
    func `chess themes fit the reserved title on a compact phone`(theme: TrainingTheme) {
        // Given
        let puzzle = puzzle(objective: .winning, theme: theme)
        let bounds = CGSize(width: 375 - 24, height: 1000)

        // When
        let natural = height(
            for: puzzle,
            in: bounds,
            size: .xxxLarge,
            reservesSpace: false,
            whiteToMove: true,
            run: nil,
        )
        let reserved = height(
            for: puzzle,
            in: bounds,
            size: .xxxLarge,
            reservesSpace: true,
            whiteToMove: true,
            run: nil,
        )

        // Then
        #expect(natural <= reserved)
    }

    @Test
    func `the series header stays in place between short and long tasks`() throws {
        // Given
        let bounds = CGSize(width: 351, height: 1000)
        let series = try #require(TrainingSeries(
            discipline: .chess,
            themes: [.mate, .combination],
            length: 10,
            difficulty: .harder,
        ))
        var run = TrainingSeriesRun(series: series)
        let short = puzzle(objective: .checkmate(moves: 1), theme: .mate)
        let long = puzzle(objective: .winning, theme: .combination)

        // When
        let first = height(for: short, in: bounds, size: .large, reservesSpace: true, whiteToMove: false, run: run)
        run.advance(short, outcome: .independent, mistakes: 0)
        let second = height(for: long, in: bounds, size: .large, reservesSpace: true, whiteToMove: true, run: run)

        // Then
        #expect(first == second)
    }

    private func height(
        for puzzle: Puzzle,
        in bounds: CGSize,
        size: DynamicTypeSize,
        reservesSpace: Bool,
        whiteToMove: Bool,
        run: TrainingSeriesRun?,
    ) -> CGFloat {
        let title = PracticeTitle(
            input: .init(
                puzzle: puzzle,
                run: run,
                turnTitle: whiteToMove ? .whiteToMove : .blackToMove,
                whiteToMove: whiteToMove,
                moveProgress: .moveProgress(2, 3),
                phase: .visible,
            ),
            reservesHeaderSpace: reservesSpace,
        )
        .environment(\.locale, Locale(identifier: "ru"))
        .dynamicTypeSize(size)
        return UIHostingController(rootView: title).sizeThatFits(in: bounds).height
    }

    private func puzzle(objective: PuzzleObjective, theme: TrainingTheme) -> Puzzle {
        Puzzle(
            id: "layout",
            discipline: .chess,
            difficulty: 1000,
            whiteToMove: true,
            position: PuzzlePosition(pieces: [:], castlingRooks: [], enPassant: nil),
            solution: [],
            objective: objective,
            theme: theme,
        )
    }
}
