// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

private struct Manifest: Decodable {
    let bytes: Int64
    let sha256: String
    let sizes: [Int64]

    func source() throws -> String {
        guard bytes > 0 else {
            throw InvalidManifest(message: "bytes must be positive")
        }
        let digits = "0123456789abcdef"
        guard sha256.utf8.count == 64, sha256.allSatisfy(digits.contains) else {
            throw InvalidManifest(message: "sha256 must contain 64 lowercase hexadecimal digits")
        }
        guard !sizes.isEmpty else {
            throw InvalidManifest(message: "sizes must contain at least one part")
        }
        var required = bytes
        for (index, size) in sizes.enumerated() {
            guard size > 0, size <= Int64.max - required else {
                throw InvalidManifest(message: "sizes[\(index)] must be positive and fit the total storage size")
            }
            required += size
        }
        // DownloadState multiplies the downloaded byte count by 100 before division.
        guard required - bytes <= Int64.max / 100 else {
            throw InvalidManifest(message: "sizes exceed the download progress limit")
        }
        return """
        // Generated from catalog.json. Do not edit.
        extension PuzzleCatalogFiles.Release {
            static let current = Self(
                bytes: \(bytes),
                sha256: "\(sha256)",
                sizes: \(sizes)
            )
        }
        """ + "\n"
    }
}

private struct InvalidManifest: Error, CustomStringConvertible {
    let message: String

    var description: String {
        message
    }
}

do {
    let arguments = CommandLine.arguments
    guard arguments.count == 3 else {
        throw InvalidManifest(message: "Expected input and output paths")
    }
    let input = URL(fileURLWithPath: arguments[1])
    let output = URL(fileURLWithPath: arguments[2])
    let manifest = try JSONDecoder().decode(Manifest.self, from: Data(contentsOf: input))
    try manifest.source().write(to: output, atomically: true, encoding: .utf8)
}
catch {
    FileHandle.standardError.write(Data("error: catalog.json: \(error)\n".utf8))
    exit(EXIT_FAILURE)
}
