// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Compression
import CryptoKit
import Foundation

struct PuzzleCatalogArchive {
    private let storage: any FileStorage
    private let release: PuzzleCatalogFiles.Release

    init(storage: any FileStorage, release: PuzzleCatalogFiles.Release) {
        self.storage = storage
        self.release = release
    }

    func extract(parts: [URL], to destination: URL) throws {
        var hasher = SHA256()
        var written: Int64 = 0
        try storage.writeFile(at: destination) { write in
            for part in parts {
                let filter = try OutputFilter(.decompress, using: .zlib) { data in
                    guard let data else {
                        return
                    }
                    guard Int64(data.count) <= release.bytes - written else {
                        throw URLError(.dataLengthExceedsMaximum)
                    }
                    written += Int64(data.count)
                    hasher.update(data: data)
                    try write(data)
                }
                try storage.readChunks(at: part) { try filter.write($0) }
                try filter.finalize()
            }
        }
        let digest = hasher.finalize().map { String(format: "%02x", $0) }.joined()
        guard written == release.bytes, digest == release.sha256 else {
            throw URLError(.cannotDecodeContentData)
        }
    }
}
