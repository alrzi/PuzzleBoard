// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation
import GRDB

actor AdaptiveCatalogSampler {
    enum ChessSampling {
        case bundledIfAvailable
        case databaseOnly
    }

    private let database: any DatabaseReader
    private let chessSampleURL: URL?
    private var chessInventory: TrainingInventory?
    private var chessSampleIndex: PuzzleCandidateIndex?
    private var draughtsIndexes: [Discipline: PuzzleCandidateIndex] = [:]

    init(database: any DatabaseReader, chessSampling: ChessSampling) {
        self.database = database
        chessSampleURL = switch chessSampling {
        case .bundledIfAvailable: Bundle.module.url(forResource: "ChessThemeSamples", withExtension: "tsv")
        case .databaseOnly: nil
        }
    }

    func inventory(in discipline: Discipline) async throws -> TrainingInventory {
        if discipline == .chess {
            if let chessInventory {
                return chessInventory
            }
            let inventory = try await database.read { db in
                // One additional puzzle distinguishes an exact count from a partial sample.
                let sampleLimit = 20000
                let themeTags = try PuzzleCatalogRecord.chessThemeTags(limit: sampleLimit + 1).fetchCursor(db)
                var countsByTheme: [TrainingTheme: Int] = [:]
                var sampledPuzzleCount = 0
                while let tags = try themeTags.next() {
                    if sampledPuzzleCount == sampleLimit {
                        return TrainingInventory(counts: countsByTheme, isPartial: true)
                    }
                    try Task.checkCancellation()
                    countsByTheme[ChessPuzzleRecord.theme(in: tags), default: 0] += 1
                    sampledPuzzleCount += 1
                }
                return TrainingInventory(counts: countsByTheme, isPartial: false)
            }
            chessInventory = inventory
            return inventory
        }
        return try await draughtsIndex(for: discipline).inventory
    }

    func candidates(
        in discipline: Discipline,
        using selection: PuzzleCandidateSelection,
        theme: TrainingTheme?,
        excluding excludedPuzzleIDs: Set<Puzzle.ID>,
    ) async throws -> [PuzzleCandidate] {
        if let theme, !TrainingTheme.available(in: discipline).contains(theme) {
            return []
        }
        if discipline == .chess {
            let chessCandidatesQuery = ChessCandidateQuery(selection: selection, excluding: excludedPuzzleIDs)
            if let theme {
                return try await database.read { db in
                    try chessCandidatesQuery.candidates(in: db, theme: theme)
                }
            }
            var chessCandidates = try await database.read { db in
                try chessCandidatesQuery.candidates(in: db)
            }
            if let index = try chessSampleIndexIfAvailable() {
                var includedPuzzleIDs = Set(chessCandidates.map(\.id))
                let themeSamples = try index.candidates(using: selection, theme: nil, excluding: excludedPuzzleIDs)
                for candidate in themeSamples where includedPuzzleIDs.insert(candidate.id).inserted {
                    chessCandidates.append(candidate)
                }
            }
            return chessCandidates
        }
        let index = try await draughtsIndex(for: discipline)
        return try index.candidates(using: selection, theme: theme, excluding: excludedPuzzleIDs)
    }

    private func draughtsIndex(for discipline: Discipline) async throws -> PuzzleCandidateIndex {
        if let cachedIndex = draughtsIndexes[discipline] {
            return cachedIndex
        }
        let index = try await database.read { db in
            let draughtsPuzzles = try PuzzleCatalogRecord.draughtsCandidates(in: discipline).fetchCursor(db)
            var candidates: [PuzzleCandidate] = []
            while let puzzle = try draughtsPuzzles.next() {
                try candidates.append(puzzle.candidate)
            }
            return PuzzleCandidateIndex(candidates)
        }
        draughtsIndexes[discipline] = index
        return index
    }

    private func chessSampleIndexIfAvailable() throws -> PuzzleCandidateIndex? {
        if let chessSampleIndex {
            return chessSampleIndex
        }
        guard let chessSampleURL else {
            return nil
        }
        var candidates: [PuzzleCandidate] = []
        for line in try String(contentsOf: chessSampleURL, encoding: .utf8).split(separator: "\n") {
            let fields = line.split(separator: "\t")
            guard fields.count == 3, let rating = Int(fields[1]) else {
                throw PuzzleArchiveError.invalidCatalog(.chess)
            }
            let theme = ChessPuzzleRecord.theme(in: String(fields[2]))
            candidates.append(PuzzleCandidate(
                id: Puzzle.ID(fields[0]), rating: rating, theme: theme,
            ))
        }
        let index = PuzzleCandidateIndex(candidates)
        chessSampleIndex = index
        return index
    }
}
