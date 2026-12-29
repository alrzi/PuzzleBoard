// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation
@testable import PuzzlePractice
import Testing

@Suite("Presenting puzzle objectives")
struct PuzzleObjectiveTitleTests {
    @Test(arguments: [
        (PuzzleObjective.checkmate(moves: 1), "Мат в 1 ход"),
        (.checkmate(moves: 2), "Мат в 2 хода"),
        (.checkmate(moves: 5), "Мат в 5 ходов"),
        (.checkmate(moves: 11), "Мат в 11 ходов"),
        (.checkmate(moves: 14), "Мат в 14 ходов"),
        (.checkmate(moves: 21), "Мат в 21 ход"),
        (.equality, "Уравняйте позицию"),
        (.advantage, "Добейтесь преимущества"),
        (.completeLine, "Найдите лучший ход"),
        (.promotion, "Проведите шашку в дамки"),
        (.safeMove, "Найдите безопасный ход"),
        (.captures(count: nil), "Выиграйте материал"),
        (.captures(count: 1), "Выиграйте шашку"),
        (.captures(count: 2), "Выиграйте две шашки"),
        (.captures(count: 3), "Выиграйте три шашки"),
        (.captures(count: 4), "Выиграйте четыре шашки"),
        (.captures(count: 5), "Выиграйте 5 шашек"),
    ])
    func `the practice title describes the goal in Russian`(objective: PuzzleObjective, expected: String) {
        // Given
        let locale = Locale(identifier: "ru")

        // When
        let title = objective.title(for: .combination, in: locale)

        // Then
        #expect(title == expected)
    }

    @Test(arguments: [
        (
            TrainingTheme.combination,
            "Как выиграть? Проверьте шахи и взятия",
            "Which checks or captures could lead to a win?",
        ),
        (.attack, "Какую угрозу сопернику трудно отразить?", "What threat would be hard to defend against?"),
        (.defense, "Отразите угрозу и создайте свою", "Stop the threat and create one of your own."),
        (.endgame, "Как выиграть? Сравните активность королей", "Which king is more active? Look for a win."),
        (.fork, "Нападите на две фигуры одним ходом", "Attack two pieces with one move."),
        (.pin, "Ищите две фигуры соперника на одной линии", "Look for two enemy pieces on the same line."),
        (.promotion, "Как довести пешку до превращения?", "How can you get a pawn to the last rank?"),
    ])
    func `winning goals explain what to look for in each theme`(
        theme: TrainingTheme,
        russian: String,
        english: String,
    ) {
        // Given
        let objective = PuzzleObjective.winning

        // When
        let ru = objective.title(for: theme, in: Locale(identifier: "ru"))
        let en = objective.title(for: theme, in: Locale(identifier: "en"))

        // Then
        #expect(ru == russian)
        #expect(en == english)
    }

    @Test
    func `the same objective has an English title`() {
        // Given
        let objective = PuzzleObjective.checkmate(moves: 21)
        let locale = Locale(identifier: "en")

        // When
        let title = objective.title(for: .combination, in: locale)

        // Then
        #expect(title == "Mate in 21")
    }
}
