// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation
import LoggingAPI
import Observation

@Observable
public final class TrainingHomeViewModel {
    struct Overview {
        let week: TrainingWeek
    }

    enum LoadState {
        case loading
        case content(Overview)
        case failure(previous: Overview?)

        var overview: Overview? {
            switch self {
            case .loading: nil
            case let .content(overview): overview
            case let .failure(previous): previous
            }
        }
    }

    private let logger: any Logger
    private let dashboard: any TrainingDashboardLoading
    let trackList: TrackListModel
    private(set) var loadAttempt = 0
    private(set) var loadState: LoadState = .loading

    init(
        logger: any Logger,
        dashboard: any TrainingDashboardLoading,
        subviewsFactory: TrainingHomeSubviewsFactory,
    ) {
        self.logger = logger
        self.dashboard = dashboard
        trackList = subviewsFactory.makeTrackListModel()
    }

    func downloadUpdatesStarted() async {
        await trackList.updatesStarted {
            loadAttempt += 1
        }
    }

    func retryTapped() {
        loadAttempt += 1
    }

    func dayMayHaveChanged() {
        loadAttempt += 1
    }

    func screenLoadTaskStarted() async {
        guard !Task.isCancelled else {
            return
        }
        await logger.trace {
            await loadDashboard()
        }
    }

    private func loadDashboard() async {
        let attempt = loadAttempt
        let previous = loadState.overview
        if case .failure = loadState {
            loadState = previous.map(LoadState.content) ?? .loading
        }
        do {
            var totals = Dictionary(uniqueKeysWithValues: trackList.tracks.map { ($0.discipline, $0.total) })
            if trackList.downloadState == .installed {
                totals[.chess] = nil
            }
            let result = try await dashboard.load(on: .now, calendar: .current, knownTotals: totals)
            guard !Task.isCancelled, loadAttempt == attempt else {
                return
            }
            trackList.dashboardLoaded(result.tracks)
            loadState = .content(Overview(week: result.week))
        }
        catch {
            if !Task.isCancelled, loadAttempt == attempt {
                if !(error is CancellationError), !(error is LoggedError) {
                    logger.error(DashboardLogEvent())
                }
                loadState = .failure(previous: previous)
            }
        }
    }
}
