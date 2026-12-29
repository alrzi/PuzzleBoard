// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import LoggingAPI

public struct TrainingHomeSubviewsFactory {
    private let logger: any Logger
    private let downloads: any PuzzleCatalogDownloading

    public init(logger: any Logger, downloads: any PuzzleCatalogDownloading) {
        self.logger = logger
        self.downloads = downloads
    }

    func makeTrackListModel() -> TrackListModel {
        TrackListModel(logger: logger, downloads: downloads)
    }
}
