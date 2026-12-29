// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import Domain
import Foundation
import Observation

@Observable
public final class TrainingSetupViewModel: Identifiable {
    enum Phase {
        case results(TrainingSeriesRun)
        case loading
        case ready(TrainingInventory)
        case failed
    }

    private let manager: any TrainingSetupManaging
    private let run: TrainingSeriesRun?
    private(set) var draft: SeriesDraft
    private(set) var phase: Phase
    private(set) var loadAttempt = 0

    var configuration: TrainingSeries? {
        phase.configuration(for: draft)
    }

    var canStart: Bool {
        configuration != nil
    }

    var primaryTitle: LocalizedStringResource {
        guard let configuration else {
            return draft.themes.isEmpty ? .chooseTopics : .setupUnavailable
        }
        return configuration.launch(current: run).title(length: configuration.length, run: run)
    }

    init(discipline: Discipline, run: TrainingSeriesRun?, manager: any TrainingSetupManaging) {
        self.manager = manager
        self.run = run
        draft = SeriesDraft(discipline: discipline, previous: run?.series)
        if let run, run.isFinished {
            phase = .results(run)
        }
        else {
            phase = .loading
        }
    }

    func screenLoadTaskStarted() async {
        guard case .loading = phase else {
            return
        }
        let discipline = draft.discipline
        let attempt = loadAttempt
        if run == nil, let previous = manager.lastStartedSeries(in: discipline) {
            draft = SeriesDraft(discipline: discipline, previous: previous)
        }
        do {
            let inventory = try await manager.inventory(in: discipline)
            guard !Task.isCancelled, attempt == loadAttempt else {
                return
            }
            draft.refresh(in: inventory)
            phase = .ready(inventory)
        }
        catch {
            guard !Task.isCancelled, attempt == loadAttempt else {
                return
            }
            phase = .failed
        }
    }

    func themeTapped(_ theme: TrainingTheme) {
        guard case let .ready(inventory) = phase else {
            return
        }
        draft.toggle(theme, in: inventory)
    }

    func allTapped() {
        guard case let .ready(inventory) = phase else {
            return
        }
        draft.toggleAll(in: inventory)
    }

    func difficultySelected(_ difficulty: TrainingDifficulty) {
        draft.difficulty = difficulty
    }

    func lengthSelected(_ length: Int) {
        guard case let .ready(inventory) = phase else {
            return
        }
        draft.selectLength(length, in: inventory)
    }

    func startTapped() -> TrainingSeries? {
        guard let configuration else {
            return nil
        }
        if configuration.launch(current: run) != .resume {
            manager.saveLastStartedSeries(configuration)
        }
        return configuration
    }

    func newSeriesTapped() {
        reload()
    }

    func retryTapped() {
        reload()
    }

    private func reload() {
        phase = .loading
        loadAttempt += 1
    }
}

private extension TrainingSetupViewModel.Phase {
    func configuration(for draft: SeriesDraft) -> TrainingSeries? {
        guard case let .ready(inventory) = self else {
            return nil
        }
        return draft.configuration(in: inventory)
    }
}

private extension TrainingSeries.Launch {
    func title(length: Int, run: TrainingSeriesRun?) -> LocalizedStringResource {
        switch self {
        case .resume:
            if let run {
                return .setupResume(run.entries.count + 1, run.length)
            }

        case .replace: return .replaceSeries(length)

        case .start: break
        }
        return .beginSeries(length)
    }
}
