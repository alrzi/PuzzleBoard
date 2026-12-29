// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BackgroundDownloads
import Domain
import Foundation
import LoggingAPI
@testable import PuzzleData
import Testing

@Suite("Background catalog installation", .timeLimit(.minutes(1)))
actor CatalogDownloadTests {
    @Test
    func `background delivery restores transfers without a screen subscriber`() async throws {
        // Given
        let storage = BootstrapStorage()
        defer { try? storage.cleanUp() }
        let files = try fixture(storage: storage, valid: true)
        files.clearParts()
        let transfers = StubBackgroundDownloader(existing: [0: 0])
        let services = makeServices(files: files, transfers: transfers)
        let (callbacks, output) = AsyncStream<Void>.makeStream()

        // When
        await services.downloads.handleBackgroundEvents(identifier: PuzzleCatalogFiles.identifier) {
            output.finish()
        }
        transfers.emit(.finishedBackgroundEvents)
        _ = await callbacks.first { _ in true }

        // Then
        let state = await services.downloads.downloadSequence.first { $0 != .preparing }
        #expect(state == .downloading(percent: 0))
    }

    @Test
    func `releasing the manager cancels the event listener without cancelling transfers`() async throws {
        // Given
        let storage = BootstrapStorage()
        defer { try? storage.cleanUp() }
        let files = try fixture(storage: storage, valid: true)
        files.clearParts()
        let transfers = StubBackgroundDownloader(existing: [:])
        let cancellation = transfers.observeListenerCancellation()
        var downloads: PuzzleCatalogDownloadManager? = makeServices(files: files, transfers: transfers).downloads
        let initial = await downloads?.downloadSequence.first { $0 != .preparing }
        try #require(initial == .available(bytes: files.release.packedBytes))

        // When
        downloads = nil

        // Then
        #expect(await cancellation.first { _ in true } == true)
        #expect(transfers.cancellationCount == 0)
    }

    @Test
    func `completed transfers install on relaunch and replace the live catalog`() async throws {
        // Given
        let storage = BootstrapStorage()
        defer { try? storage.cleanUp() }
        let files = try fixture(storage: storage, valid: true)
        let services = makeServices(files: files)
        let downloads = services.downloads
        let catalog = services.catalog

        // When
        let result = await downloads.downloadSequence.first { $0 == .installed || $0 == .failed }

        // Then
        #expect(result == .installed)
        #expect(try await catalog.puzzleCount(in: .chess) == 6_217_718)
        #expect(try files.puzzleDatabase.openInstalled().configuration.readonly)
        #expect(!storage.exists(at: files.part(0)))
        #expect(!storage.exists(at: files.part(1)))
    }

    @Test
    func `checksum failure preserves the starter and the previous file`() async throws {
        // Given
        let storage = BootstrapStorage()
        defer { try? storage.cleanUp() }
        let files = try fixture(storage: storage, valid: false)
        let original = Data("previous".utf8)
        try storage.write(original, to: files.installed)
        let services = DataLoggerSpy().trace {
            makeServices(files: files)
        }
        let downloads = services.downloads
        let catalog = services.catalog

        // When
        let result = await downloads.downloadSequence.first { $0 == .installed || $0 == .failed }

        // Then
        #expect(result == .failed)
        #expect(services.logger.entries.map(\.event.description) == ["install_failed"])
        #expect(services.logger.entries.first?.traceID != nil)
        #expect(try await catalog.puzzleCount(in: .chess) == 10849)
        #expect(try storage.read(at: files.installed) == original)
        #expect(!storage.exists(at: storage.directory.appending(path: "Puzzles.partial")))
    }

    @Test
    func `an interrupted transfer preserves valid parts and rejects truncated downloads`() async throws {
        // Given
        let storage = BootstrapStorage()
        defer { try? storage.cleanUp() }
        let files = try fixture(storage: storage, valid: true)
        try storage.removeExisting(at: files.part(1))
        let services = makeServices(files: files)
        let downloads = services.downloads
        let catalog = services.catalog

        // When
        let state = await downloads.downloadSequence.first { $0 != .preparing }

        // Then
        let percent = Int(files.release.sizes[0] * 100 / files.release.packedBytes)
        #expect(state == .paused(percent: percent))

        // When
        var subscription = downloads.downloadSequence.makeAsyncIterator()
        let replayed = await subscription.next()

        // Then
        #expect(replayed == .paused(percent: percent))
        #expect(files.savedParts().contains(0))
        #expect(throws: URLError.self) {
            try files.save(files.part(1), index: 1)
        }
        #expect(try await catalog.puzzleCount(in: .chess) == 10849)
    }

    @Test
    func `concurrent starts enqueue each part once and progress only changes with the percentage`() async throws {
        // Given
        let storage = BootstrapStorage()
        defer { try? storage.cleanUp() }
        let files = try fixture(storage: storage, valid: true)
        files.clearParts()
        let transfers = StubBackgroundDownloader(existing: [:])
        let services = makeServices(files: files, transfers: transfers)
        let downloads = services.downloads
        let catalog = services.catalog
        let initial = await downloads.downloadSequence.first { @Sendable in $0 != .preparing }
        try #require(initial == .available(bytes: files.release.packedBytes))

        // When
        await services.logger.trace {
            await runConcurrently(times: 100, downloads.startDownload)
        }

        // Then
        #expect(transfers.requests == [0, 1])
        var states = await downloads.downloadSequence.stream().makeAsyncIterator()
        #expect(await states.next() == .downloading(percent: 0))

        // When
        let bytes = files.release.sizes[0] / 2
        transfers.emit(.progress(index: 0, bytes: bytes))
        transfers.emit(.progress(index: 0, bytes: bytes))
        transfers.emit(.failed(index: 1))
        transfers.emit(.failed(index: 0))
        let (callbacks, output) = AsyncStream<Void>.makeStream()
        await downloads.handleBackgroundEvents(identifier: PuzzleCatalogFiles.identifier) {
            output.finish()
        }
        transfers.emit(.finishedBackgroundEvents)
        _ = await callbacks.first { _ in true }

        // Then
        let errors = services.logger.entries
        #expect(errors.map(\.event.description) == ["transfer_failed", "transfer_failed"])
        let parts = errors.compactMap { entry -> Int? in
            guard case let .index(part) = entry.parameters.first?.value else {
                return nil
            }
            return part
        }
        #expect(parts == [1, 0])
        let trace = try #require(errors.first?.traceID)
        #expect(errors.last?.traceID == trace)
        #expect(await states.next() == .downloading(percent: Int(bytes * 100 / files.release.packedBytes)))
        #expect(await states.next() == .failed)
        #expect(try await catalog.puzzleCount(in: .chess) == 10849)
    }

    @Test
    func `failed background installation retains the caller trace`() async throws {
        // Given
        let storage = BootstrapStorage()
        defer { try? storage.cleanUp() }
        let files = try fixture(storage: storage, valid: false)
        let missing = try storage.read(at: files.part(1))
        try storage.removeExisting(at: files.part(1))
        let transfers = StubBackgroundDownloader(existing: [:])
        let services = makeServices(files: files, transfers: transfers)
        let downloads = services.downloads
        _ = await downloads.downloadSequence.first { $0 != .preparing }

        // When
        await services.logger.trace {
            services.logger.error(TestLogEvent())
            await downloads.startDownload()
        }
        try storage.write(missing, to: files.part(1))
        transfers.emit(.completed(index: 1))
        let result = await downloads.downloadSequence.first { $0 == .installed || $0 == .failed }

        // Then
        #expect(result == .failed)
        let entries = services.logger.entries
        try #require(entries.count == 2)
        let trace = try #require(entries[0].traceID)
        #expect(entries[1].event.description == "install_failed")
        #expect(entries[1].traceID == trace)
    }

    @Test
    func `resume downloads only missing parts and publishes installed together with the new database`() async throws {
        // Given
        let storage = BootstrapStorage()
        defer { try? storage.cleanUp() }
        let files = try fixture(storage: storage, valid: true)
        let missing = try storage.read(at: files.part(1))
        try storage.removeExisting(at: files.part(1))
        let transfers = StubBackgroundDownloader(existing: [:])
        let services = makeServices(files: files, transfers: transfers)
        let downloads = services.downloads
        let catalog = services.catalog
        let percent = Int(files.release.sizes[0] * 100 / files.release.packedBytes)
        let initial = await downloads.downloadSequence.first { $0 != .preparing }
        try #require(initial == .paused(percent: percent))

        // When
        await services.logger.trace {
            await downloads.startDownload()
        }

        // Then
        #expect(transfers.requests == [1])
        var states = await downloads.downloadSequence.stream().makeAsyncIterator()
        #expect(await states.next() == .downloading(percent: percent))
        #expect(try await catalog.puzzleCount(in: .chess) == 10849)

        // When
        try storage.write(missing, to: files.part(1))
        transfers.emit(.completed(index: 1))

        // Then
        #expect(await states.next() == .installing)
        #expect(await states.next() == .installed)
        #expect(services.logger.entries.isEmpty)
        #expect(try await catalog.puzzleCount(in: .chess) == 6_217_718)

        // When
        await downloads.startDownload()

        // Then
        #expect(transfers.requests == [1])
    }

    @Test
    func `restored tasks count existing progress and are not started twice`() async throws {
        // Given
        let storage = BootstrapStorage()
        defer { try? storage.cleanUp() }
        let files = try fixture(storage: storage, valid: true)
        try storage.removeExisting(at: files.part(1))
        let received = files.release.sizes[1] / 2
        let transfers = StubBackgroundDownloader(existing: [0: 1, 1: received])
        let downloads = makeServices(files: files, transfers: transfers).downloads
        let percent = Int((files.release.sizes[0] + received) * 100 / files.release.packedBytes)

        // When
        let initial = await downloads.downloadSequence.first { $0 != .preparing }

        // Then
        #expect(initial == .downloading(percent: percent))

        // When
        await downloads.startDownload()

        // Then
        #expect(transfers.requests.isEmpty)
    }

    @Test(arguments: [true, false])
    func `background callbacks preserve progress in both delivery orders`(eventsFirst: Bool) async throws {
        // Given
        let storage = BootstrapStorage()
        defer { try? storage.cleanUp() }
        let files = try fixture(storage: storage, valid: true)
        files.clearParts()
        let transfers = StubBackgroundDownloader(existing: [0: 0])
        let downloads = makeServices(files: files, transfers: transfers).downloads
        let initial = await downloads.downloadSequence.first { $0 != .preparing }
        try #require(initial == .downloading(percent: 0))
        var states = await downloads.downloadSequence.stream().makeAsyncIterator()
        #expect(await states.next() == initial)

        // When
        let (callbacks, output) = AsyncStream<Void>.makeStream()
        if eventsFirst {
            transfers.emit(.finishedBackgroundEvents)
            transfers.emit(.progress(index: 0, bytes: files.release.sizes[0]))
            let percent = Int(files.release.sizes[0] * 100 / files.release.packedBytes)
            #expect(await states.next() == .downloading(percent: percent))
        }
        await downloads.handleBackgroundEvents(identifier: PuzzleCatalogFiles.identifier) {
            output.yield()
        }
        if !eventsFirst {
            transfers.emit(.finishedBackgroundEvents)
        }
        var iterator = callbacks.makeAsyncIterator()
        let delivered: Void? = await iterator.next()

        // Then
        #expect(delivered != nil)

        // When
        transfers.emit(.failed(index: 0))

        // Then
        #expect(await states.next() == .failed)
    }

    @Test
    func `pause keeps finished parts across restart and resume requests only the remainder`() async throws {
        // Given
        let storage = BootstrapStorage()
        defer { try? storage.cleanUp() }
        let files = try fixture(storage: storage, valid: true)
        try storage.removeExisting(at: files.part(1))
        let transfers = StubBackgroundDownloader(existing: [1: 10])
        let services = makeServices(files: files, transfers: transfers)
        let downloads = services.downloads
        let catalog = services.catalog
        _ = await downloads.downloadSequence.first { $0 != .preparing }

        // When
        await downloads.pauseDownload()

        // Then
        let saved = Int((files.release.sizes[0] + 10) * 100 / files.release.packedBytes)
        var paused = downloads.downloadSequence.makeAsyncIterator()
        #expect(await paused.next() == .paused(percent: saved))
        #expect(transfers.cancellationCount == 0)
        #expect(transfers.isPaused)
        #expect(files.savedParts() == [0])
        #expect(files.isPaused())
        #expect(try await catalog.puzzleCount(in: .chess) == 10849)

        // When
        let resumed = StubBackgroundDownloader(existing: [1: 10])
        let reopened = makeServices(files: files, transfers: resumed).downloads
        let initial = await reopened.downloadSequence.first { $0 != .preparing }

        // Then
        #expect(initial == .paused(percent: saved))

        // When
        await reopened.startDownload()

        // Then
        #expect(!files.isPaused())
        #expect(resumed.requests.isEmpty)
        #expect(!resumed.isPaused)
    }

    @Test
    func `pause before any part completes retains bytes and resumes the same transfers`() async throws {
        // Given
        let storage = BootstrapStorage()
        defer { try? storage.cleanUp() }
        let files = try fixture(storage: storage, valid: true)
        files.clearParts()
        let transfers = StubBackgroundDownloader(existing: [:])
        let downloads = makeServices(files: files, transfers: transfers).downloads
        _ = await downloads.downloadSequence.first { $0 != .preparing }
        await downloads.startDownload()
        let bytes = files.release.sizes[0] / 2
        let percent = Int(bytes * 100 / files.release.packedBytes)
        transfers.emit(.progress(index: 0, bytes: bytes))
        _ = await downloads.downloadSequence.first { $0 == .downloading(percent: percent) }

        // When
        for _ in 0..<3 {
            await downloads.pauseDownload()
            var paused = downloads.downloadSequence.makeAsyncIterator()
            #expect(await paused.next() == .paused(percent: percent))
            #expect(transfers.isPaused)
            await downloads.startDownload()
            var resumed = downloads.downloadSequence.makeAsyncIterator()
            #expect(await resumed.next() == .downloading(percent: percent))
            #expect(!transfers.isPaused)
        }

        // Then
        #expect(transfers.requests == [0, 1])
        #expect(transfers.cancellationCount == 0)
        await downloads.cancelDownload()
    }

    @Test
    func `pausing before the first part survives relaunch and can be discarded`() async throws {
        // Given
        let storage = BootstrapStorage()
        defer { try? storage.cleanUp() }
        let files = try fixture(storage: storage, valid: true)
        files.clearParts()
        let transfers = StubBackgroundDownloader(existing: [:])
        let downloads = makeServices(files: files, transfers: transfers).downloads
        _ = await downloads.downloadSequence.first { $0 != .preparing }

        // When
        await downloads.startDownload()
        await downloads.pauseDownload()

        // Then
        let reopened = makeServices(files: files).downloads
        let initial = await reopened.downloadSequence.first { $0 != .preparing }
        #expect(initial == .paused(percent: 0))

        // When
        await reopened.cancelDownload()
        var states = reopened.downloadSequence.makeAsyncIterator()

        // Then
        #expect(await states.next() == .available(bytes: files.release.packedBytes))
        #expect(!files.isPaused())
    }

    @Test(arguments: [true, false])
    func `cancelling active or paused downloads discards all parts and allows a fresh start`(paused: Bool) async throws {
        // Given
        let storage = BootstrapStorage()
        defer { try? storage.cleanUp() }
        let files = try fixture(storage: storage, valid: true)
        try storage.removeExisting(at: files.part(1))
        let transfers = StubBackgroundDownloader(existing: [1: 10])
        let services = makeServices(files: files, transfers: transfers)
        let downloads = services.downloads
        let catalog = services.catalog
        _ = await downloads.downloadSequence.first { @Sendable in $0 != .preparing }
        if paused {
            await downloads.pauseDownload()
        }

        // When
        await runConcurrently(times: 20, downloads.cancelDownload)

        // Then
        var states = downloads.downloadSequence.makeAsyncIterator()
        #expect(await states.next() == .available(bytes: files.release.packedBytes))
        #expect(files.savedParts().isEmpty)
        #expect(!files.isPaused())
        #expect(transfers.cancellationCount == 1)
        #expect(try await catalog.puzzleCount(in: .chess) == 10849)

        // When
        await downloads.startDownload()

        // Then
        #expect(transfers.requests == [0, 1])
    }
}
