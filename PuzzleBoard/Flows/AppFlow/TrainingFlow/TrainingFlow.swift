// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Observation
import PuzzlePractice
import TrainingSetup

@Observable
final class TrainingFlow {
    enum Event {
        case trackExhausted
    }

    private let practiceFactory: PuzzlePracticeFactory
    private let setupFactory: TrainingSetupFactory
    private var drafts: [Discipline: PuzzlePracticeViewModel] = [:]
    private var discipline: Discipline?
    private(set) var setup: TrainingSetupViewModel?

    var practice: PuzzlePracticeViewModel? {
        discipline.flatMap { drafts[$0] }
    }

    var hasExhaustedTrack: Bool {
        discipline != nil && practice == nil
    }

    var canLeave: Bool {
        setup == nil && practice?.canLeavePuzzle != false
    }

    init(practiceFactory: PuzzlePracticeFactory, setupFactory: TrainingSetupFactory) {
        self.practiceFactory = practiceFactory
        self.setupFactory = setupFactory
    }

    func open(_ selection: Discipline) {
        discipline = selection
        let previous = drafts[selection]
        guard previous?.hasUnfinishedPuzzle != true else {
            return
        }
        let theme = previous?.run == nil ? previous?.theme : nil
        let mode = PracticeMode.single(discipline: selection, difficulty: .standard, theme: theme)
        drafts[selection] = practiceFactory.viewModel(mode: mode)
    }

    func openSeries(_ series: TrainingSeries) {
        discipline = series.discipline
        let run = drafts[series.discipline]?.run
        if series.launch(current: run) != .resume {
            let mode = PracticeMode.series(TrainingSeriesRun(series: series))
            drafts[series.discipline] = practiceFactory.viewModel(mode: mode)
        }
    }

    func closed() {
        discipline = nil
    }

    func trackExhausted(from id: ObjectIdentifier) -> Event? {
        guard let discipline, let practice, ObjectIdentifier(practice) == id, canLeave else {
            return nil
        }
        drafts[discipline] = nil
        return .trackExhausted
    }

    func themesTapped(from id: ObjectIdentifier) {
        guard let discipline, let practice, ObjectIdentifier(practice) == id, canLeave else {
            return
        }
        setup = setupFactory.viewModel(discipline: discipline)
    }

    func seriesFinished(from id: ObjectIdentifier) {
        if practice?.run?.isFinished == true {
            themesTapped(from: id)
        }
    }

    func setupDismissed(from id: ObjectIdentifier) {
        guard let discipline, setup?.id == id else {
            return
        }
        setup = nil
        if practice?.run?.isFinished == true {
            let mode = PracticeMode.single(discipline: discipline, difficulty: .standard, theme: nil)
            drafts[discipline] = practiceFactory.viewModel(mode: mode)
        }
    }

    func seriesStarted(_ series: TrainingSeries, from id: ObjectIdentifier) {
        guard setup?.id == id, series.discipline == discipline, practice?.canLeavePuzzle == true else {
            return
        }
        setup = nil
        openSeries(series)
    }

    func reviewTapped(from id: ObjectIdentifier) {
        guard let discipline, setup?.id == id, let practice, practice.canLeavePuzzle,
              let review = practice.run?.makeReview()
        else {
            return
        }
        setup = nil
        drafts[discipline] = practiceFactory.viewModel(mode: .series(review))
    }
}
