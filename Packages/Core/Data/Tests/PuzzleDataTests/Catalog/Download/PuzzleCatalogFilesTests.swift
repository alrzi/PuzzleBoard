// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation
@testable import PuzzleData
import Testing

@Suite("Puzzle Catalog Files")
struct PuzzleCatalogFilesTests {
    @Test
    func `current release paths are resolved without creating storage`() throws {
        // Given
        let storage = BootstrapStorage()
        let release = PuzzleCatalogFiles.Release.current

        // When
        let files = PuzzleCatalogFiles(storage: storage)

        // Then
        #expect(files.installed == storage.directory.appending(path: "Catalog/\(release.sha256)/Puzzles.sqlite"))
        #expect(files.sources.count == release.sizes.count)
        let first = try #require(files.sources.first)
        #expect(first.scheme == "https")
        #expect(first.lastPathComponent == "Puzzles-00.deflate")
        #expect(!storage.exists(at: storage.directory))
    }

    @Test(arguments: [(Int64?(109), false), (110, true), (nil, true)])
    func `space includes the database and only missing parts`(
        capacity: Int64?,
        expected: Bool,
    ) throws {
        // Given
        let storage = BootstrapStorage(capacity: capacity)
        let directory = storage.directory
        let files = PuzzleCatalogFiles(
            release: .init(bytes: 100, sha256: "", sizes: [20, 10]),
            folder: directory,
            baseURL: directory,
            storage: storage,
        )

        // When
        let fits = try files.hasSpace(for: [1])

        // Then
        #expect(fits == expected)
    }
}
