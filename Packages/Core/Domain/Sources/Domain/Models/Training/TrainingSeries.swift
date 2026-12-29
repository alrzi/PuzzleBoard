// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public struct TrainingSeries: Equatable, Sendable {
    public enum Launch: Sendable {
        case start
        case resume
        case replace
    }

    public static let lengths = [5, 10, 15, 20]

    public let discipline: Discipline
    public let themes: [TrainingTheme]
    public let length: Int
    public private(set) var difficulty: TrainingDifficulty

    public init?(discipline: Discipline, themes: [TrainingTheme], length: Int, difficulty: TrainingDifficulty) {
        guard Self.lengths.contains(length), !themes.isEmpty, themes.count <= length,
              Set(themes).count == themes.count,
              Set(themes).isSubset(of: TrainingTheme.available(in: discipline))
        else {
            return nil
        }
        self.discipline = discipline
        self.themes = themes
        self.length = length
        self.difficulty = difficulty
    }

    public func launch(current: TrainingSeriesRun?) -> Launch {
        guard let current, current.series.discipline == discipline, !current.isFinished else {
            return .start
        }
        return current.series == self && !current.isReview ? .resume : .replace
    }

    public func taskCount(for theme: TrainingTheme) -> Int {
        guard let index = themes.firstIndex(of: theme) else {
            return 0
        }
        return length / themes.count + (index < length % themes.count ? 1 : 0)
    }

    public func fits(_ inventory: TrainingInventory) -> Bool {
        themes.allSatisfy { taskCount(for: $0) <= inventory.counts[$0, default: 0] }
    }

    mutating func increaseDifficulty() {
        difficulty = difficulty == .easier ? .standard : .harder
    }

    public static func availableLengths(
        in inventory: TrainingInventory,
        discipline: Discipline,
        themes: [TrainingTheme],
        difficulty: TrainingDifficulty,
    ) -> [Int] {
        lengths.filter { length in
            let series = Self(discipline: discipline, themes: themes, length: length, difficulty: difficulty)
            return series?.fits(inventory) == true
        }
    }
}
