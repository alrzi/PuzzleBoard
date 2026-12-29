// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public struct TrackProgress: Identifiable, Sendable {
    public let discipline: Discipline
    public let solved: Int
    public let total: Int

    public var id: Discipline {
        discipline
    }

    public init(discipline: Discipline, solved: Int, total: Int) {
        self.discipline = discipline
        self.solved = solved
        self.total = total
    }
}
