// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public protocol PuzzleCatalogDownloading {
    associatedtype DownloadObservation: AsyncSequence<PuzzleCatalogDownloadState, Never>

    var downloadSequence: DownloadObservation { get }

    func startDownload() async
    func pauseDownload() async
    func cancelDownload() async
    func handleBackgroundEvents(identifier: String, completion: @escaping @Sendable () -> Void) async
}
