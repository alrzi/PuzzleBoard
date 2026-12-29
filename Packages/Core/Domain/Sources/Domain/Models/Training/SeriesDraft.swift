// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public struct SeriesDraft: Sendable {
    public let discipline: Discipline
    public private(set) var themes: [TrainingTheme]
    public private(set) var length: Int
    public var difficulty: TrainingDifficulty

    public var available: [TrainingTheme] {
        discipline == .chess
            ? [.fork, .pin, .mate, .attack, .defense, .combination, .endgame, .promotion]
            : [.capture, .kings, .combination, .promotion, .safety]
    }

    public init(discipline: Discipline, previous: TrainingSeries?) {
        self.discipline = discipline
        themes = previous?.themes ?? (discipline == .chess ? [.fork, .pin] : [.capture, .kings])
        length = previous?.length ?? 10
        difficulty = previous?.difficulty ?? .standard
    }

    public func selectable(in inventory: TrainingInventory) -> [TrainingTheme] {
        available.filter { inventory.counts[$0, default: 0] > 0 }
    }

    public func series(length: Int) -> TrainingSeries? {
        TrainingSeries(discipline: discipline, themes: themes, length: length, difficulty: difficulty)
    }

    public func availableLengths(in inventory: TrainingInventory) -> [Int] {
        TrainingSeries.availableLengths(in: inventory, discipline: discipline, themes: themes, difficulty: difficulty)
    }

    public func configuration(in inventory: TrainingInventory) -> TrainingSeries? {
        guard let series = series(length: length), series.fits(inventory) else {
            return nil
        }
        return series
    }

    public mutating func refresh(in inventory: TrainingInventory) {
        let options = selectable(in: inventory)
        themes.removeAll { !options.contains($0) }
        adjustLength(for: inventory)
    }

    public mutating func toggle(_ theme: TrainingTheme, in inventory: TrainingInventory) {
        guard selectable(in: inventory).contains(theme) else {
            return
        }
        if let index = themes.firstIndex(of: theme) {
            themes.remove(at: index)
        }
        else {
            themes.append(theme)
        }
        adjustLength(for: inventory)
    }

    public mutating func toggleAll(in inventory: TrainingInventory) {
        let options = selectable(in: inventory)
        themes = themes.count == options.count ? [] : options
        adjustLength(for: inventory)
    }

    public mutating func selectLength(_ length: Int, in inventory: TrainingInventory) {
        if availableLengths(in: inventory).contains(length) {
            self.length = length
        }
    }

    private mutating func adjustLength(for inventory: TrainingInventory) {
        let lengths = availableLengths(in: inventory)
        if let nearest = lengths.min(by: { abs($0 - length) < abs($1 - length) }) {
            length = nearest
        }
    }
}
