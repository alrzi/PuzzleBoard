// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation
@testable import PuzzleData

struct BootstrapStorage: FileStorage {
    private let local = LocalFileStorage()
    let directory = URL.temporaryDirectory.appending(path: UUID().uuidString)
    var capacity: Int64?

    func prepare() throws {
        try createDirectory(at: directory)
    }

    func cleanUp() throws {
        try removeIfPresent(at: directory)
    }

    func read(at url: URL) throws -> Data {
        var data = Data()
        try readChunks(at: url) { data.append($0) }
        return data
    }

    func write(_ data: Data, to url: URL) throws {
        try writeFile(at: url) { append in try append(data) }
    }

    func removeExisting(at url: URL) throws {
        guard exists(at: url) else {
            throw CocoaError(.fileNoSuchFile)
        }
        try removeIfPresent(at: url)
    }

    var supportDirectory: URL {
        directory
    }

    func applicationSupportDirectory() throws -> URL {
        guard local.exists(at: directory) else {
            throw CocoaError(.fileNoSuchFile)
        }
        return directory
    }

    func createDirectory(at directory: URL) throws {
        try local.createDirectory(at: directory)
    }

    func excludeFromBackup(at directory: URL) throws {
        try local.excludeFromBackup(at: directory)
    }

    func availableCapacity(at directory: URL) throws -> Int64? {
        capacity
    }

    func size(at file: URL) -> Int64? {
        local.size(at: file)
    }

    func createMarker(at file: URL) throws {
        try local.createMarker(at: file)
    }

    func readChunks(at file: URL, consume: (Data) throws -> Void) throws {
        try local.readChunks(at: file, consume: consume)
    }

    func writeFile(at file: URL, produce: (@escaping (Data) throws -> Void) throws -> Void) throws {
        try local.writeFile(at: file, produce: produce)
    }

    func exists(at file: URL) -> Bool {
        local.exists(at: file)
    }

    func removeIfPresent(at file: URL) throws {
        try local.removeIfPresent(at: file)
    }

    func move(from source: URL, to destination: URL) throws {
        try local.move(from: source, to: destination)
    }

    func install(from source: URL, to destination: URL) throws {
        try local.install(from: source, to: destination)
    }
}
