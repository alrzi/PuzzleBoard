// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

protocol FileStorage: Sendable {
    var supportDirectory: URL { get }

    func applicationSupportDirectory() throws -> URL
    func createDirectory(at directory: URL) throws
    func excludeFromBackup(at directory: URL) throws
    func availableCapacity(at directory: URL) throws -> Int64?
    func size(at file: URL) -> Int64?
    func createMarker(at file: URL) throws
    func readChunks(at file: URL, consume: (Data) throws -> Void) throws
    func writeFile(at file: URL, produce: (@escaping (Data) throws -> Void) throws -> Void) throws
    func exists(at file: URL) -> Bool
    func removeIfPresent(at file: URL) throws
    func move(from source: URL, to destination: URL) throws
    func install(from source: URL, to destination: URL) throws
}
