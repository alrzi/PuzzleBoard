// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation

actor StubPuzzleCatalog: PuzzleCatalog {
    private let updates: [PuzzleCatalogDownloadState]
    private let available: [Discipline: Set<Puzzle.ID>]
    private var shouldFailNextRead = false
    private(set) var countReads = 0

    init(available: [Discipline: Set<Puzzle.ID>]) {
        self.init(available: available, updates: [.installed])
    }

    init(available: [Discipline: Set<Puzzle.ID>], updates: [PuzzleCatalogDownloadState]) {
        self.updates = updates
        self.available = available
    }

    func failNextRead() {
        shouldFailNextRead = true
    }

    func puzzleCount(in discipline: Discipline) throws -> Int {
        countReads += 1
        try checkRead()
        return available[discipline, default: []].count
    }

    func missingCount(in discipline: Discipline, among ids: Set<Puzzle.ID>) async throws -> Int {
        try checkRead()
        return ids.subtracting(available[discipline, default: []]).count
    }

    func puzzle(id _: Puzzle.ID, in _: Discipline) async throws -> Puzzle? {
        nil
    }

    func candidates(
        in _: Discipline,
        using _: PuzzleCandidateSelection,
        theme _: TrainingTheme?,
        excluding _: Set<Puzzle.ID>,
    ) async throws -> [PuzzleCandidate] {
        []
    }

    private func checkRead() throws {
        if shouldFailNextRead {
            shouldFailNextRead = false
            throw CocoaError(.fileReadCorruptFile)
        }
    }
}

extension StubPuzzleCatalog: PuzzleCatalogDownloading {
    nonisolated var downloadSequence: AsyncStream<PuzzleCatalogDownloadState> {
        AsyncStream { continuation in
            for update in updates {
                continuation.yield(update)
            }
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
