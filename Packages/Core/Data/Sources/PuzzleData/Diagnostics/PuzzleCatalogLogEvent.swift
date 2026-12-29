// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import LoggingAPI

struct PuzzleCatalogLogEvent: LogEvent {
    static let module: StaticString = "puzzle_data"
    static let insufficientSpace = Self("insufficient_space", parameters: [])
    static let prepareFailed = Self("prepare_failed", parameters: [])
    static let pauseFailed = Self("pause_failed", parameters: [])
    static let discardFailed = Self("discard_failed", parameters: [])
    static let installFailed = Self("install_failed", parameters: [])

    let name: StaticString
    let parameters: [(key: StaticString, value: LogValue)]

    private init(_ name: StaticString, parameters: [(key: StaticString, value: LogValue)]) {
        self.name = name
        self.parameters = parameters
    }

    static func transferFailed(index: Int) -> Self {
        Self("transfer_failed", parameters: [("part", .index(index))])
    }
}
