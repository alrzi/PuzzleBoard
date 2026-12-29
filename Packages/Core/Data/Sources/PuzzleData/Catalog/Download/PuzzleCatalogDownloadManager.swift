// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AsyncExtensions
import BackgroundDownloads
import Domain
import Foundation
import LoggingAPI

final class PuzzleCatalogDownloadManager: PuzzleCatalogDownloading {
    private let demand: AsyncStream<Void>.Continuation
    private let listener: Task<Void, Never>
    private let state: CurrentValueAsyncSequence<DownloadState>
    private let files: PuzzleCatalogFiles
    private let transfers: any BackgroundDownloading
    private let logger: any Logger
    private let install: @Sendable () async -> Void

    var downloadSequence: CurrentValueObservation<PuzzleCatalogDownloadState> {
        demand.finish()
        return state.observe(\.download)
    }

    init(
        logger: any Logger,
        files: PuzzleCatalogFiles,
        restoreInstalled: @escaping @Sendable () async -> Bool,
        transfers: any BackgroundDownloading,
        onCatalogReady: @escaping @Sendable () async throws -> Void,
    ) {
        state = CurrentValueAsyncSequence(DownloadState(release: files.release))
        self.files = files
        self.logger = logger
        install = { [state] in
            let trace = await state.value.transferTrace
            do {
                try await Task.detached(priority: .utility) {
                    defer { files.clearParts() }
                    try files.install()
                }.value
                try await onCatalogReady()
                await state.withValue { $0.finishInstallation(.installed) }
            }
            catch {
                trace.resume { logger.error(PuzzleCatalogLogEvent.installFailed) }
                await state.withValue { $0.finishInstallation(.failed) }
            }
        }
        self.transfers = transfers
        // Restore once, on first observation or background delivery, outside app assembly.
        let requests = AsyncStream<Void>.makeStream()
        demand = requests.continuation
        listener = Task { [state, files, transfers, events = transfers.events, install] in
            _ = await requests.stream.first { _ in true }
            guard !Task.isCancelled else {
                return
            }
            await Self.restore(
                state: state,
                files: files,
                restoreInstalled: restoreInstalled,
                synchronizeTransfers: transfers.synchronizeTransfers,
                install: install,
            )
            for await event in events {
                let result = await Self.receive(event, state: state)
                switch result {
                case .ignored:
                    break

                case .install:
                    await install()

                case let .failed(trace, index):
                    trace.resume { logger.error(PuzzleCatalogLogEvent.transferFailed(index: index)) }
                }
            }
        }
    }

    deinit {
        listener.cancel()
    }

    func startDownload() async {
        guard let remaining = await state.withValue({ $0.reserveDownload() }) else {
            return
        }
        do {
            try files.prepare()
            guard try files.hasSpace(for: remaining) else {
                logger.error(PuzzleCatalogLogEvent.insufficientSpace)
                await state.withValue { $0.download = .insufficientSpace }
                return
            }
            try files.clearPause()
        }
        catch {
            logger.error(PuzzleCatalogLogEvent.prepareFailed)
            await state.withValue { $0.download = .failed }
            return
        }
        if await state.value.hasTransfers {
            _ = await transfers.synchronizeTransfers(paused: false)
        }
        let shouldInstall = await state.withValue { [transfers] current in
            let missing = current.start()
            for index in missing {
                transfers.download(index)
            }
            return current.download == .installing
        }
        if shouldInstall {
            await install()
        }
    }

    func pauseDownload() async {
        guard await state.withValue({ $0.reservePause() }) else {
            return
        }
        do {
            try files.markPaused()
        }
        catch {
            logger.error(PuzzleCatalogLogEvent.pauseFailed)
            let shouldInstall = await state.withValue { $0.advance() }
            if shouldInstall {
                await install()
            }
            return
        }
        let active = await transfers.synchronizeTransfers(paused: true)
        await state.withValue { $0.finishPause(transfers: active) }
    }

    func cancelDownload() async {
        guard await state.withValue({ $0.reserveCancellation() }) else {
            return
        }
        await transfers.cancelAll()
        // Wait for any file already being saved by the session delegate.
        let pending = state.observe(\.hasTransfers)
        await Task { _ = await pending.first { !$0 } }.value
        do {
            try files.discardDownload()
            await state.withValue { $0.reset() }
        }
        catch {
            logger.error(PuzzleCatalogLogEvent.discardFailed)
            let saved = files.savedParts()
            await state.withValue { $0.discardFailed(saved: saved) }
        }
    }

    func handleBackgroundEvents(identifier: String, completion: @escaping @Sendable () -> Void) async {
        guard identifier == PuzzleCatalogFiles.identifier else {
            completion()
            return
        }
        demand.finish()
        let callback = await state.withValue { $0.backgroundEvents.register(completion) }
        callback?()
    }

    private static func restore(
        state: CurrentValueAsyncSequence<DownloadState>,
        files: PuzzleCatalogFiles,
        restoreInstalled: @Sendable () async -> Bool,
        synchronizeTransfers: (Bool) async -> [Int: Int64],
        install: @Sendable () async -> Void,
    ) async {
        if await restoreInstalled() {
            files.clearParts()
            await state.withValue { $0.download = .installed }
            return
        }
        let paused = files.isPaused()
        let active = await synchronizeTransfers(paused)
        let saved = files.savedParts()
        let shouldInstall = await state.withValue { $0.restore(active: active, saved: saved, paused: paused) }
        if shouldInstall {
            await install()
        }
    }

    private static func receive(
        _ event: BackgroundDownloadEvent,
        state: CurrentValueAsyncSequence<DownloadState>,
    ) async -> DownloadState.TransferResult {
        switch event {
        case .finishedBackgroundEvents:
            let callback = await state.withValue { $0.backgroundEvents.finish() }
            callback?()
            return .ignored

        case let .progress(index, bytes):
            await state.withValue { $0.recordProgress(index: index, bytes: bytes) }
            return .ignored

        case let .completed(index):
            return await state.withValue { $0.finishTransfer(index: index, saved: true) }

        case let .failed(index):
            return await state.withValue { $0.finishTransfer(index: index, saved: false) }
        }
    }
}
