// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

struct LocalFileStorage: FileStorage {
    var supportDirectory: URL {
        .applicationSupportDirectory
    }

    func applicationSupportDirectory() throws -> URL {
        try FileManager.default.url(
            for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true,
        )
    }

    func createDirectory(at directory: URL) throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    func excludeFromBackup(at directory: URL) throws {
        var folder = directory
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try folder.setResourceValues(values)
    }

    func availableCapacity(at directory: URL) throws -> Int64? {
        try directory.resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey])
            .volumeAvailableCapacityForImportantUsage
    }

    func size(at file: URL) -> Int64? {
        var url = file
        url.removeCachedResourceValue(forKey: .fileSizeKey)
        guard let size = try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize else {
            return nil
        }
        return Int64(size)
    }

    func createMarker(at file: URL) throws {
        try Data().write(to: file, options: .atomic)
    }

    func readChunks(at file: URL, consume: (Data) throws -> Void) throws {
        let input = try FileHandle(forReadingFrom: file)
        defer { try? input.close() }
        while let chunk = try input.read(upToCount: 256 * 1024), !chunk.isEmpty {
            try Task.checkCancellation()
            try consume(chunk)
        }
    }

    func writeFile(at file: URL, produce: (@escaping (Data) throws -> Void) throws -> Void) throws {
        try Data().write(to: file)
        let output = try FileHandle(forWritingTo: file)
        do {
            try produce { try output.write(contentsOf: $0) }
            try output.synchronize()
        }
        catch {
            try? output.close()
            throw error
        }
        try output.close()
    }

    func exists(at file: URL) -> Bool {
        FileManager.default.fileExists(atPath: file.path)
    }

    func removeIfPresent(at file: URL) throws {
        if exists(at: file) {
            try FileManager.default.removeItem(at: file)
        }
    }

    func move(from source: URL, to destination: URL) throws {
        try FileManager.default.moveItem(at: source, to: destination)
    }

    func install(from source: URL, to destination: URL) throws {
        if exists(at: destination) {
            _ = try FileManager.default.replaceItemAt(destination, withItemAt: source)
        }
        else {
            try move(from: source, to: destination)
        }
    }
}
