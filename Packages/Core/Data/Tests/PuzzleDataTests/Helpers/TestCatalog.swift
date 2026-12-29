// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import PuzzleData

func testCatalog() throws -> SQLitePuzzleCatalog {
    try SQLitePuzzleCatalog(
        database: PuzzleCatalogFiles(storage: LocalFileStorage()).puzzleDatabase.openStarter(),
    )
}

extension PuzzleCatalogFiles {
    var puzzleDatabase: PuzzleCatalogDatabase {
        PuzzleCatalogDatabase(installedURL: installed, expectedBytes: release.bytes)
    }
}
