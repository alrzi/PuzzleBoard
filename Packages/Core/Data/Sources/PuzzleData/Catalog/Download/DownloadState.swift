// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import LoggingAPI

struct DownloadState {
    enum TransferResult {
        case ignored
        case install
        case failed(LogTrace, index: Int)
    }

    enum BackgroundEvents {
        case idle
        case waiting(@Sendable () -> Void)
        case delivered

        mutating func register(_ completion: @escaping @Sendable () -> Void) -> (@Sendable () -> Void)? {
            switch self {
            case .delivered:
                self = .idle
                return completion

            case .idle:
                self = .waiting(completion)
                return nil

            case let .waiting(previous):
                self = .waiting(completion)
                return previous
            }
        }

        mutating func finish() -> (@Sendable () -> Void)? {
            guard case let .waiting(completion) = self else {
                self = .delivered
                return nil
            }
            self = .idle
            return completion
        }
    }

    private let sizes: [Int64]
    private let packedBytes: Int64
    private var completed = Set<Int>()
    private var active: [Int: Int64] = [:]

    private var percent: Int {
        guard packedBytes > 0 else {
            return 0
        }
        let saved = completed.reduce(Int64.zero) { $0 + sizes[$1] }
        let downloaded = active.values.reduce(saved, +)
        return min(99, Int(downloaded * 100 / packedBytes))
    }

    var hasTransfers: Bool {
        !active.isEmpty
    }

    private(set) var transferTrace = LogTrace.current
    var download: PuzzleCatalogDownloadState
    var backgroundEvents = BackgroundEvents.idle

    init(release: PuzzleCatalogFiles.Release) {
        sizes = release.sizes
        packedBytes = release.packedBytes
        download = .preparing
    }

    mutating func reserveDownload() -> [Int]? {
        switch download {
        case .available, .paused, .failed, .insufficientSpace:
            transferTrace = .current
            download = .preparing
            return sizes.indices.filter { !completed.contains($0) }

        case .preparing, .downloading, .pausing, .cancelling, .installing, .installed:
            return nil
        }
    }

    mutating func reservePause() -> Bool {
        guard case let .downloading(percent) = download else {
            return false
        }
        download = .pausing(percent: percent)
        return true
    }

    mutating func finishPause(transfers: [Int: Int64]) {
        for (index, bytes) in transfers where active[index] != nil {
            active[index] = max(active[index] ?? 0, bytes)
        }
        download = .paused(percent: percent)
    }

    mutating func reserveCancellation() -> Bool {
        switch download {
        case .downloading, .paused, .failed, .insufficientSpace:
            download = .cancelling
            return true

        case .available, .preparing, .pausing, .cancelling, .installing, .installed:
            return false
        }
    }

    mutating func reset() {
        completed.removeAll()
        download = .available(bytes: packedBytes)
    }

    mutating func discardFailed(saved: Set<Int>) {
        completed = saved
        download = .failed
    }

    mutating func start() -> [Int] {
        let missing = sizes.indices.filter { !completed.contains($0) && active[$0] == nil }
        for index in missing {
            active[index] = 0
        }
        _ = advance()
        return missing
    }

    mutating func restore(active transfers: [Int: Int64], saved: Set<Int>, paused: Bool) -> Bool {
        completed = saved
        active = transfers.filter { !saved.contains($0.key) }
        if paused {
            download = .paused(percent: percent)
            return false
        }
        if active.isEmpty, completed.isEmpty {
            download = .available(bytes: packedBytes)
            return false
        }
        return advance()
    }

    mutating func recordProgress(index: Int, bytes: Int64) {
        guard case .downloading = download, active[index] != nil else {
            return
        }
        active[index] = max(active[index] ?? 0, bytes)
        download = .downloading(percent: percent)
    }

    mutating func finishTransfer(index: Int, saved: Bool) -> TransferResult {
        guard active.removeValue(forKey: index) != nil else {
            return .ignored
        }
        if saved {
            completed.insert(index)
        }
        switch download {
        case .downloading:
            if advance() {
                return .install
            }
            return saved ? .ignored : .failed(transferTrace, index: index)

        case .paused:
            download = .paused(percent: percent)
            return .ignored

        default:
            return .ignored
        }
    }

    mutating func finishInstallation(_ result: PuzzleCatalogDownloadState) {
        completed.removeAll()
        download = result
    }

    mutating func advance() -> Bool {
        if !active.isEmpty {
            download = .downloading(percent: percent)
            return false
        }
        if completed.count == sizes.count {
            download = .installing
            return true
        }
        download = completed.isEmpty ? .failed : .paused(percent: percent)
        return false
    }
}
