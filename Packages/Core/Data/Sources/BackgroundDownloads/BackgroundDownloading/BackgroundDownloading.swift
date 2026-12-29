// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

package enum BackgroundDownloadEvent {
    case progress(index: Int, bytes: Int64)
    case completed(index: Int)
    case failed(index: Int)
    case finishedBackgroundEvents
}

package protocol BackgroundDownloading: Sendable {
    var events: AsyncStream<BackgroundDownloadEvent> { get }

    func synchronizeTransfers(paused: Bool) async -> [Int: Int64]
    func download(_ index: Int)
    func cancelAll() async
}
