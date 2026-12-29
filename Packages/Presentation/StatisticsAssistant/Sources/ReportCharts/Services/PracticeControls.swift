// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain

@MainActor
package struct PracticeControls {
    package let availability: PracticeAvailability
    package let onPracticeTapped: (TrainingSeries) -> Void

    package init(availability: PracticeAvailability, onPracticeTapped: @escaping (TrainingSeries) -> Void) {
        self.availability = availability
        self.onPracticeTapped = onPracticeTapped
    }

    func start(_ series: TrainingSeries, choice: inout PracticeChoice) {
        let run = availability.run(in: series.discipline)
        if series.launch(current: run) == .replace {
            choice.replacement = series
        }
        else {
            onPracticeTapped(series)
        }
    }

    func confirmReplacement(_ choice: inout PracticeChoice) {
        guard let replacement = choice.replacement else {
            return
        }
        choice.replacement = nil
        onPracticeTapped(replacement)
    }
}
