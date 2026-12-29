// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import SwiftUI

/// Only the exercise comes from the report. The app supplies controls after decoding.
package struct PracticeCard: NativeUIComponent, InteractiveElement {
    package static let name = PracticeExercise.name
    package static let usage = PracticeExercise.usage
    package static let propertySchemas = PracticeExercise.propertySchemas
    package static let slotSchemas = PracticeExercise.slotSchemas

    package let exercise: PracticeExercise
    package var controls: PracticeControls?

    package var body: some View {
        PracticeSuggestion(card: exercise, controls: controls)
    }

    package static func make(from arguments: GeneratedContent) throws -> Self {
        try Self(exercise: PracticeExercise.make(from: arguments))
    }
}
