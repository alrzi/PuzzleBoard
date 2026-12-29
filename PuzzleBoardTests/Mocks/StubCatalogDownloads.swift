// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain

actor StubCatalogDownloads: PuzzleCatalogDownloading {
    nonisolated var downloadSequence: AsyncStream<PuzzleCatalogDownloadState> {
        AsyncStream { $0.finish() }
    }

    func startDownload() {}
    func pauseDownload() {}
    func cancelDownload() {}
    func handleBackgroundEvents(identifier _: String, completion: @escaping @Sendable () -> Void) {
        completion()
    }
}
