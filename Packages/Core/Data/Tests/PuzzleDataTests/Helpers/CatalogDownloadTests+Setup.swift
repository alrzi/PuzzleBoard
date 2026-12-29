// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BackgroundDownloads
import CryptoKit
import Foundation
import GRDB
@testable import PuzzleData

extension CatalogDownloadTests {
    func runConcurrently(times: Int, _ action: @escaping () async -> Void) async {
        let tasks = (0..<times).map { _ in
            Task {
                self.preconditionIsolated()
                await action()
            }
        }
        for task in tasks {
            await task.value
        }
    }

    struct CatalogServices {
        let logger: DataLoggerSpy
        let downloads: PuzzleCatalogDownloadManager
        let catalog: PuzzleCatalogProxy
    }

    func makeServices(files: PuzzleCatalogFiles) -> CatalogServices {
        makeServices(
            files: files,
            transfers: BackgroundDownloader(configuration: .ephemeral, sources: files.sources, save: files.save),
        )
    }

    func makeServices(
        files: PuzzleCatalogFiles,
        transfers: any BackgroundDownloading,
    ) -> CatalogServices {
        let logger = DataLoggerSpy()
        let catalog = PuzzleCatalogProxy(database: files.puzzleDatabase, logger: logger)
        let downloads = PuzzleCatalogDownloadManager(
            logger: logger,
            files: files,
            restoreInstalled: catalog.restoreInstalledCatalog,
            transfers: transfers,
        ) { [catalog] in
            try await catalog.activateDownloadedCatalog()
        }
        return CatalogServices(logger: logger, downloads: downloads, catalog: catalog)
    }

    func fixture(storage: BootstrapStorage, valid: Bool) throws -> PuzzleCatalogFiles {
        try storage.prepare()
        let directory = storage.directory
        let url = directory.appending(path: "fixture.sqlite")
        let database = try DatabaseQueue(path: url.path)
        try database.write { db in
            try db.execute(sql: """
            CREATE TABLE catalog_stats (discipline TEXT, total INTEGER);
            INSERT INTO catalog_stats VALUES ('chess', 6217718);
            CREATE TABLE snapshot (official_rows INTEGER);
            INSERT INTO snapshot VALUES (6217718);
            CREATE TABLE puzzle (discipline TEXT);
            INSERT INTO puzzle VALUES ('chess');
            """)
        }
        try database.close()
        let content = try storage.read(at: url)
        let midpoint = content.count / 2
        let parts = try [content.prefix(midpoint), content.suffix(from: midpoint)].map { chunk in
            try (Data(chunk) as NSData).compressed(using: .zlib) as Data
        }
        let hash = SHA256.hash(data: content).map { String(format: "%02x", $0) }.joined()
        let files = PuzzleCatalogFiles(
            release: .init(
                bytes: Int64(content.count),
                sha256: valid ? hash : "invalid",
                sizes: parts.map { Int64($0.count) },
            ),
            folder: directory,
            baseURL: directory,
            storage: storage,
        )
        for (index, data) in parts.enumerated() {
            try storage.write(data, to: files.part(index))
        }
        return files
    }
}
