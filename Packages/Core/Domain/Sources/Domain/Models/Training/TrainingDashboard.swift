// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public struct TrainingDashboard: Sendable {
    public let week: TrainingWeek
    public let tracks: [TrackProgress]

    public init(week: TrainingWeek, tracks: [TrackProgress]) {
        self.week = week
        self.tracks = tracks
    }
}
