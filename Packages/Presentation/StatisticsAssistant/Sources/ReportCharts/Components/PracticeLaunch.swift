// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import SwiftUI

struct PracticeLaunch: View {
    @State private var currentRun: TrainingSeriesRun?
    @Binding var choice: PracticeChoice

    let controls: PracticeControls
    let series: TrainingSeries

    var body: some View {
        let resume = series.launch(current: currentRun) == .resume
        Button {
            controls.start(series, choice: &choice)
        } label: {
            Text(resume ? .resumePractice : .startPractice)
                .frame(maxWidth: .infinity, minHeight: 32)
        }
        .buttonStyle(.borderedProminent)
        .onAppear {
            currentRun = controls.availability.run(in: series.discipline)
        }
        .confirmationDialog(
            Text(.replacePractice),
            isPresented: Binding(
                get: { choice.replacement != nil },
                set: { presented in
                    if !presented {
                        choice.cancelReplacement()
                    }
                },
            ),
            titleVisibility: .visible,
        ) {
            Button(.replaceAndStart, role: .destructive) { controls.confirmReplacement(&choice) }
            Button(.cancelPractice, role: .cancel) { choice.cancelReplacement() }
        }
    }
}
