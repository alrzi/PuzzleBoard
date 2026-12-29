// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

#if DEBUG
    import Foundation

    final class PreviewProgress: PracticeProgressManaging {
        private var solved = 4

        func record(_: TrainingEvent) {}
        func start(_: Puzzle) {}

        func solvedCount(on _: Date, calendar _: Calendar) -> Int {
            solved
        }

        func submit(_: Puzzle, result _: TrainingAttemptResult) -> Bool {
            solved += 1
            return true
        }
    }
#endif
