// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import LoggingAPI

actor PuzzleCatalogProxy: PuzzleCatalog, TrainingInventoryReading, PuzzleCatalogActivating {
    private struct Active {
        let puzzleCatalog: SQLitePuzzleCatalog
        let source: PuzzleCatalogSource
    }

    private let database: PuzzleCatalogDatabase
    private let logger: any Logger
    private var current: Active?

    init(database: PuzzleCatalogDatabase, logger: any Logger) {
        self.database = database
        self.logger = logger
    }

    func restoreInstalledCatalog() async -> Bool {
        if let current {
            return current.source == .installed
        }
        return restoreInstalled()
    }

    func activateDownloadedCatalog() async throws {
        let installed = try database.openInstalled()
        current = Active(puzzleCatalog: SQLitePuzzleCatalog(database: installed), source: .installed)
    }

    func inventory(in discipline: Discipline) async throws -> TrainingInventory {
        try await currentCatalog().inventory(in: discipline)
    }

    func puzzleCount(in discipline: Discipline) async throws -> Int {
        try await currentCatalog().puzzleCount(in: discipline)
    }

    func missingCount(in discipline: Discipline, among ids: Set<Puzzle.ID>) async throws -> Int {
        try await currentCatalog().missingCount(in: discipline, among: ids)
    }

    func puzzle(id: Puzzle.ID, in discipline: Discipline) async throws -> Puzzle? {
        try await currentCatalog().puzzle(id: id, in: discipline)
    }

    func candidates(
        in discipline: Discipline,
        using selection: PuzzleCandidateSelection,
        theme: TrainingTheme?,
        excluding ids: Set<Puzzle.ID>,
    ) async throws -> [PuzzleCandidate] {
        try await currentCatalog().candidates(in: discipline, using: selection, theme: theme, excluding: ids)
    }

    private func restoreInstalled() -> Bool {
        guard let installed = try? database.openInstalled() else {
            return false
        }
        current = Active(puzzleCatalog: SQLitePuzzleCatalog(database: installed), source: .installed)
        return true
    }

    private func currentCatalog() throws -> SQLitePuzzleCatalog {
        if let current {
            return current.puzzleCatalog
        }
        if restoreInstalled(), let current {
            return current.puzzleCatalog
        }
        do {
            let starter = try SQLitePuzzleCatalog(database: database.openStarter())
            current = Active(puzzleCatalog: starter, source: .starter)
            return starter
        }
        catch {
            guard !(error is CancellationError) else {
                throw error
            }
            logger.error(StorageLogEvent.puzzleCatalogOpenFailed)
            throw LoggedError(error)
        }
    }
}
