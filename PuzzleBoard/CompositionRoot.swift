// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Logging
import LoggingAPI
import PuzzleData

@MainActor
enum CompositionRoot {
    static func start(onDownloadsReady: (any PuzzleCatalogDownloading) -> Void) -> AppFlow {
        let logger = LoggingFactory.make(subsystem: "alrzi.PuzzleBoard")
        return logger.trace {
            let data = DataAssembly(logger: logger)
            let puzzleCatalog = data.makeCatalog()
            let progress = data.makeProgress()
            let downloads = data.makeDownloads(
                restoreInstalled: puzzleCatalog.restoreInstalledCatalog,
                onCatalogReady: puzzleCatalog.activateDownloadedCatalog,
            )

            let domain = DomainAssembly(
                puzzleCatalog: puzzleCatalog,
                progress: progress,
                appearancePreferences: data.makeAppearancePreferences(),
                seriesPreferences: data.makeSeriesPreferences(),
                onboardingPreferences: data.makeOnboardingPreferences(),
            )
            let appearance = domain.makeAppearance()
            let runs = domain.makeRuns()

            let flow = AppFlowAssembly(
                domain: domain,
                publisher: progress,
                appearance: appearance,
                runs: runs,
                downloads: downloads,
                agent: data.makeAgent(),
                logger: logger,
            ).makeFlow()

            onDownloadsReady(downloads)
            return flow
        }
    }
}
