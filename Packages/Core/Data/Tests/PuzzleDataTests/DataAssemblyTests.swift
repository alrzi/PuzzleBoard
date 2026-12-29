// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation
import LoggingAPI
@testable import PuzzleData
import Testing

struct DataAssemblyTests {
    @Test
    func `assembly creates fresh services without opening databases`() async throws {
        // Given
        let storage = BootstrapStorage()
        try storage.prepare()
        defer { try? storage.cleanUp() }

        // When
        let data = DataAssembly(logger: DataLoggerSpy(), storage: storage, downloadConfiguration: .ephemeral)
        let catalog = data.makeCatalog()
        let progress = data.makeProgress()
        let domain = DomainAssembly(
            puzzleCatalog: catalog,
            progress: progress,
            appearancePreferences: data.makeAppearancePreferences(),
            seriesPreferences: data.makeSeriesPreferences(),
            onboardingPreferences: data.makeOnboardingPreferences(),
        )
        let dashboard = try await domain.makeDashboard().load(on: .now, calendar: .current, knownTotals: [:])

        // Then
        #expect(catalog as AnyObject !== data.makeCatalog() as AnyObject)
        #expect(progress as AnyObject !== data.makeProgress() as AnyObject)
        #expect(dashboard.tracks.contains { $0.discipline == .chess && $0.total > 0 })
    }

    @Test
    func `a new runs manager starts without the previous active series`() throws {
        // Given
        let storage = BootstrapStorage()
        try storage.prepare()
        defer { try? storage.cleanUp() }
        let data = DataAssembly(logger: DataLoggerSpy(), storage: storage, downloadConfiguration: .ephemeral)
        let domain = DomainAssembly(
            puzzleCatalog: data.makeCatalog(),
            progress: data.makeProgress(),
            appearancePreferences: data.makeAppearancePreferences(),
            seriesPreferences: data.makeSeriesPreferences(),
            onboardingPreferences: data.makeOnboardingPreferences(),
        )
        let appearance = domain.makeAppearance()
        let first = domain.makeRuns()
        let reader: any TrainingRunsProviding = first
        let series = try #require(TrainingSeries(
            discipline: .chess, themes: [.fork], length: 5, difficulty: .standard,
        ))
        let run = TrainingSeriesRun(series: series)

        // When
        first.start(run)
        let second = domain.makeRuns()

        // Then
        #expect(reader.current[.chess]?.id == run.id)
        #expect(second.current.isEmpty)
        #expect(appearance as AnyObject !== domain.makeAppearance() as AnyObject)
    }

    @Test
    func `progress opens on demand and retries after failure without blocking the catalog`() async throws {
        // Given
        let storage = BootstrapStorage()
        defer { try? storage.cleanUp() }
        let logger = DataLoggerSpy()
        let data = DataAssembly(logger: logger, storage: storage, downloadConfiguration: .ephemeral)
        let progress = data.makeProgress()
        let puzzleCatalog = data.makeCatalog()
        _ = data.makeAgent()
        #expect(logger.entries.isEmpty)

        // When
        await #expect(throws: LoggedError.self) {
            try await progress.attempts(in: .chess)
        }

        // Then
        #expect(try await puzzleCatalog.puzzleCount(in: .chess) > 0)
        #expect(logger.entries.map(\.event.description) == ["progress_open_failed"])

        // When
        try storage.prepare()
        #expect(!storage.exists(at: storage.directory.appending(path: "TrainingProgress.sqlite")))

        // Then
        #expect(try await progress.attempts(in: .chess).isEmpty)
        #expect(storage.exists(at: storage.directory.appending(path: "TrainingProgress.sqlite")))
        #expect(logger.entries.count == 1)
    }
}
