// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

struct PuzzleCatalogFiles {
    struct Release {
        let bytes: Int64
        let sha256: String
        let sizes: [Int64]

        var packedBytes: Int64 {
            sizes.reduce(0, +)
        }
    }

    static let identifier = "alrzi.puzzleboard.catalog.20261202"

    private let folder: URL
    private let baseURL: URL?
    private let storage: any FileStorage

    private var staging: URL {
        folder.appending(path: "Puzzles.partial")
    }

    private var pauseMarker: URL {
        folder.appending(path: "Paused")
    }

    let release: Release

    var sources: [URL] {
        guard let baseURL else {
            return []
        }
        return release.sizes.indices.map { baseURL.appending(path: part($0).lastPathComponent) }
    }

    var installed: URL {
        folder.appending(path: "Puzzles.sqlite")
    }

    init(storage: any FileStorage) {
        let release = Release.current
        self.init(
            release: release,
            folder: storage.supportDirectory.appending(
                components: "Catalog",
                release.sha256,
                directoryHint: .isDirectory,
            ),
            baseURL: URL(string: "https://github.com/alrzi/PuzzleBoard-Catalog/releases/download/v2026.12.02/"),
            storage: storage,
        )
    }

    init(release: Release, folder: URL, baseURL: URL?, storage: any FileStorage) {
        self.release = release
        self.folder = folder
        self.baseURL = baseURL
        self.storage = storage
    }

    func isPaused() -> Bool {
        storage.exists(at: pauseMarker)
    }

    func savedParts() -> Set<Int> {
        Set(release.sizes.indices.filter { storage.size(at: part($0)) == release.sizes[$0] })
    }

    func prepare() throws {
        guard baseURL != nil else {
            throw URLError(.badURL)
        }
        try storage.createDirectory(at: folder)
        try storage.excludeFromBackup(at: folder)
    }

    func hasSpace(for remaining: [Int]) throws -> Bool {
        guard let capacity = try storage.availableCapacity(at: folder) else {
            return true
        }
        let required = remaining.reduce(release.bytes) { $0 + release.sizes[$1] }
        return capacity >= required
    }

    func part(_ index: Int) -> URL {
        folder.appending(path: String(format: "Puzzles-%02d.deflate", index))
    }

    func save(_ temporary: URL, index: Int) throws {
        guard release.sizes.indices.contains(index), storage.size(at: temporary) == release.sizes[index] else {
            throw URLError(.cannotDecodeContentData)
        }
        let destination = part(index)
        if storage.size(at: destination) == release.sizes[index] {
            return
        }
        try storage.removeIfPresent(at: destination)
        try storage.move(from: temporary, to: destination)
    }

    func markPaused() throws {
        try storage.createMarker(at: pauseMarker)
    }

    func clearPause() throws {
        try storage.removeIfPresent(at: pauseMarker)
    }

    func discardDownload() throws {
        let temporary = release.sizes.indices.map(part) + [staging]
        for file in temporary {
            try storage.removeIfPresent(at: file)
        }
        try clearPause()
    }

    func clearParts() {
        for index in release.sizes.indices {
            try? storage.removeIfPresent(at: part(index))
        }
    }

    func install() throws {
        defer { try? storage.removeIfPresent(at: staging) }
        let archive = PuzzleCatalogArchive(storage: storage, release: release)
        try archive.extract(parts: release.sizes.indices.map(part), to: staging)
        try storage.install(from: staging, to: installed)
    }
}
