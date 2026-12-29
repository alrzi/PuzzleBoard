// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation
import GRDB

struct PuzzleCatalogDatabase {
    let installedURL: URL
    let expectedBytes: Int64

    func openStarter() throws -> any DatabaseReader {
        guard let url = Bundle.module.url(forResource: "Puzzles", withExtension: "sqlite") else {
            throw CocoaError(.fileNoSuchFile, userInfo: [NSFilePathErrorKey: "Puzzles.sqlite"])
        }
        return try open(at: url)
    }

    func openInstalled() throws -> any DatabaseReader {
        // A download can replace the file at the same URL between attempts.
        var url = installedURL
        url.removeCachedResourceValue(forKey: .fileSizeKey)
        let size = try url.resourceValues(forKeys: [.fileSizeKey]).fileSize
        guard let size, Int64(size) == expectedBytes else {
            throw CocoaError(.fileReadCorruptFile)
        }
        let connection = try open(at: url)
        try connection.read { db in
            let valid = try Bool.fetchOne(db, sql: """
            SELECT total = (SELECT official_rows FROM snapshot) AND total > 0
            FROM catalog_stats WHERE discipline = 'chess'
            """)
            guard valid == true else {
                throw PuzzleArchiveError.invalidCatalog(.chess)
            }
        }
        return connection
    }

    private func open(at url: URL) throws -> any DatabaseReader {
        try SQLiteDatabase(url: url, isReadOnly: true).open()
    }
}
