// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import Domain
import Foundation

@Component(
    name: "practiceCard",
    description: "A playable series for one game and theme. Give an independent target percentage and concrete steps.",
)
package struct PracticeExercise: UIConfigurable {
    package let discipline: Discipline
    package let theme: TrainingTheme
    package let difficulty: TrainingDifficulty
    package let title: String
    package let subtitle: String
    package let lengthLabel: String
    package let targetLabel: String
    @Guide(.minimum(1), .maximum(100))
    package let targetPercent: Int
    package let stepsLabel: String
    @Guide(.minCount(1), .maxCount(5))
    package let steps: [String]

    package init(
        discipline: Discipline,
        theme: TrainingTheme,
        difficulty: TrainingDifficulty,
        title: String,
        subtitle: String,
        lengthLabel: String,
        targetLabel: String,
        targetPercent: Int,
        stepsLabel: String,
        steps: [String],
    ) throws(UIIssue) {
        guard (1...100).contains(targetPercent) else {
            throw UIIssue(path: UIPath(Field.targetPercent), reason: .targetPercentage)
        }
        guard (1...5).contains(steps.count),
              steps.allSatisfy({ !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty })
        else {
            throw UIIssue(path: UIPath(Field.steps), reason: .practiceSteps)
        }
        guard TrainingTheme.available(in: discipline).contains(theme) else {
            throw UIIssue(path: UIPath(Field.theme), reason: .invalidPracticeTheme)
        }
        self.discipline = discipline
        self.theme = theme
        self.difficulty = difficulty
        self.title = title
        self.subtitle = subtitle
        self.lengthLabel = lengthLabel
        self.targetLabel = targetLabel
        self.targetPercent = targetPercent
        self.stepsLabel = stepsLabel
        self.steps = steps
    }

    package func series(length: Int) -> TrainingSeries? {
        TrainingSeries(discipline: discipline, themes: [theme], length: length, difficulty: difficulty)
    }
}

extension Discipline: @retroactive Generable {}
extension TrainingTheme: @retroactive Generable {}
extension TrainingDifficulty: @retroactive Generable {}
