// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BackgroundDownloads
import Domain
import Foundation
import KeyValueStorage
import LoggingAPI
import NetworkService

public final class DataAssembly {
    private let logger: any Logger
    private let files: PuzzleCatalogFiles
    private let database: PuzzleCatalogDatabase
    private let progress: ProgressDatabase
    private let downloadConfiguration: URLSessionConfiguration

    public convenience init(logger: any Logger) {
        self.init(
            logger: logger,
            storage: LocalFileStorage(),
            downloadConfiguration: .background(withIdentifier: PuzzleCatalogFiles.identifier),
        )
    }

    init(logger: any Logger, storage: any FileStorage, downloadConfiguration: URLSessionConfiguration) {
        self.logger = logger
        self.downloadConfiguration = downloadConfiguration
        files = PuzzleCatalogFiles(storage: storage)
        database = PuzzleCatalogDatabase(installedURL: files.installed, expectedBytes: files.release.bytes)
        progress = ProgressDatabase(storage: storage, logger: logger)
    }

    public func makeCatalog() -> any PuzzleCatalog & TrainingInventoryReading & PuzzleCatalogActivating {
        PuzzleCatalogProxy(database: database, logger: logger)
    }

    public func makeProgress() -> any TrainingProgressStore {
        TrainingProgress(logger: logger, connection: progress.connection, widget: .init(store: .standard))
    }

    public func makeDownloads(
        restoreInstalled: @escaping @Sendable () async -> Bool,
        onCatalogReady: @escaping @Sendable () async throws -> Void,
    ) -> any PuzzleCatalogDownloading {
        PuzzleCatalogDownloadManager(
            logger: logger,
            files: files,
            restoreInstalled: restoreInstalled,
            transfers: BackgroundDownloader(
                configuration: downloadConfiguration,
                sources: files.sources,
                save: files.save,
            ),
            onCatalogReady: onCatalogReady,
        )
    }

    public func makeAgent() -> any StatisticsAgent {
        ChatGPTStatisticsAgent(
            logger: logger,
            queryExecutor: StatisticsQueryExecutor(connection: progress.connection),
            network: NetworkServiceContainer.make(
                session: .init(configuration: .ephemeral),
                configuration: .init(maxRetries: 0, logLevel: .disabled),
            ),
        )
    }

    public func makeAppearancePreferences() -> any AppearancePreferences {
        AppearanceDefaults(store: .standard)
    }

    public func makeSeriesPreferences() -> any TrainingSeriesPreferences {
        TrainingSeriesDefaults(store: .standard)
    }

    public func makeOnboardingPreferences() -> any PracticeOnboardingPreferences {
        PracticeOnboardingDefaults(store: .standard)
    }
}
