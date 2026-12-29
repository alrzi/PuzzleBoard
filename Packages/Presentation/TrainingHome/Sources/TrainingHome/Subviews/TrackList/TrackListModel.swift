// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import LoggingAPI
import Observation

@Observable
final class TrackListModel {
    private let logger: any Logger
    private let downloads: any PuzzleCatalogDownloading

    private(set) var tracks: [TrackProgress] = []
    private(set) var downloadBytes: Int64?
    private(set) var downloadState: PuzzleCatalogDownloadState = .preparing

    init(logger: any Logger, downloads: any PuzzleCatalogDownloading) {
        self.logger = logger
        self.downloads = downloads
    }

    func dashboardLoaded(_ tracks: [TrackProgress]) {
        self.tracks = tracks
    }

    func downloadTapped() {
        Task {
            await logger.trace {
                await downloads.startDownload()
            }
        }
    }

    func pauseTapped() {
        Task {
            await logger.trace {
                await downloads.pauseDownload()
            }
        }
    }

    func cancelTapped() {
        Task {
            await logger.trace {
                await downloads.cancelDownload()
            }
        }
    }

    func updatesStarted(onInstalled: () -> Void) async {
        for await update in downloads.downloadSequence {
            guard !Task.isCancelled else {
                return
            }
            guard update != .preparing, downloadState != update else {
                continue
            }
            if case let .available(bytes) = update {
                downloadBytes = bytes
            }
            downloadState = update
            if update == .installed {
                onInstalled()
            }
        }
    }
}
