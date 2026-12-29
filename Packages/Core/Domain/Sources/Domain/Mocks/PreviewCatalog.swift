// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

#if DEBUG
    import Foundation

    struct PreviewCatalog: PuzzleCatalogDownloading {
        var downloadSequence: AsyncStream<PuzzleCatalogDownloadState> {
            AsyncStream { continuation in
                continuation.yield(.installed)
                continuation.finish()
            }
        }

        func startDownload() {}
        func pauseDownload() {}
        func cancelDownload() {}

        func handleBackgroundEvents(identifier _: String, completion: @escaping @Sendable () -> Void) {
            completion()
        }
    }
#endif
