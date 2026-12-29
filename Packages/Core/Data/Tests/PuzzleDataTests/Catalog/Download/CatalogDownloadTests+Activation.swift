// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation
@testable import PuzzleData
import Testing

extension CatalogDownloadTests {
    @Test
    func `launch falls back to the starter while activation requires a valid installed catalog`() async throws {
        // Given
        let storage = BootstrapStorage()
        defer { try? storage.cleanUp() }
        let files = try fixture(storage: storage, valid: true)

        // When
        let initial = PuzzleCatalogProxy(database: files.puzzleDatabase, logger: DataLoggerSpy())

        // Then
        #expect(try await initial.puzzleCount(in: .chess) == 10849)
        #expect(!storage.exists(at: files.installed))

        // When
        try storage.write(Data(repeating: 0, count: Int(files.release.bytes)), to: files.installed)

        // Then
        let reopened = PuzzleCatalogProxy(database: files.puzzleDatabase, logger: DataLoggerSpy())
        #expect(try await reopened.puzzleCount(in: .chess) == 10849)
        #expect(throws: (any Error).self) {
            try files.puzzleDatabase.openInstalled()
        }
    }

    @Test
    func `relaunch uses the installed catalog without downloading again`() async throws {
        // Given
        let storage = BootstrapStorage()
        defer { try? storage.cleanUp() }
        let files = try fixture(storage: storage, valid: true)

        // When
        try files.install()
        files.clearParts()

        // Then
        let database = try files.puzzleDatabase.openInstalled()
        #expect(database.configuration.readonly)

        // When
        let transfers = StubBackgroundDownloader(existing: [:])
        let services = makeServices(files: files, transfers: transfers)
        let downloads = services.downloads
        let catalog = services.catalog
        let restored = await downloads.downloadSequence.first { $0 != .preparing }

        // Then
        #expect(restored == .installed)

        // When
        await downloads.startDownload()

        // Then
        #expect(transfers.requests.isEmpty)
        #expect(try await catalog.puzzleCount(in: .chess) == 6_217_718)
    }

    @Test
    func `a shared proxy keeps concurrent readers on a complete catalog during activation`() async throws {
        // Given
        let storage = BootstrapStorage()
        defer { try? storage.cleanUp() }
        let files = try fixture(storage: storage, valid: true)

        // When
        let proxy = PuzzleCatalogProxy(database: files.puzzleDatabase, logger: DataLoggerSpy())

        // Then
        #expect(try await proxy.puzzleCount(in: .chess) == 10849)

        // When
        try files.install()

        try await withThrowingTaskGroup(of: Int.self) { group in
            for _ in 0..<50 {
                group.addTask { try await proxy.puzzleCount(in: .chess) }
            }
            try await proxy.activateDownloadedCatalog()
            for try await count in group {
                #expect(count == 10849 || count == 6_217_718)
            }
        }

        // Then
        #expect(try await proxy.puzzleCount(in: .chess) == 6_217_718)
    }

    @Test
    func `an unreadable replacement keeps the same working catalog`() async throws {
        // Given
        let storage = BootstrapStorage()
        defer { try? storage.cleanUp() }
        let files = try fixture(storage: storage, valid: true)
        let catalog = PuzzleCatalogProxy(database: files.puzzleDatabase, logger: DataLoggerSpy())

        #expect(try await catalog.puzzleCount(in: .chess) == 10849)

        // When
        try storage.write(Data("not SQLite".utf8), to: files.installed)

        // Then
        await #expect(throws: (any Error).self) {
            try await catalog.activateDownloadedCatalog()
        }
        #expect(try await catalog.puzzleCount(in: .chess) == 10849)

        // When
        try files.install()
        try await catalog.activateDownloadedCatalog()

        // Then
        #expect(try await catalog.puzzleCount(in: .chess) == 6_217_718)
    }
}
