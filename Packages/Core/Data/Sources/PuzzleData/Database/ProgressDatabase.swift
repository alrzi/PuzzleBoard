// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation
import GRDB
import LoggingAPI

actor ProgressDatabase {
    private let storage: any FileStorage
    private let logger: any Logger
    private var cached: (any DatabaseWriter)?

    init(storage: any FileStorage, logger: any Logger) {
        self.storage = storage
        self.logger = logger
    }

    func connection() async throws -> any DatabaseWriter {
        if let cached {
            return cached
        }
        do {
            let writer = try open()
            cached = writer
            return writer
        }
        catch {
            guard !(error is CancellationError) else {
                throw error
            }
            logger.error(StorageLogEvent.progressOpenFailed)
            throw LoggedError(error)
        }
    }

    private func open() throws -> any DatabaseWriter {
        let directory = try storage.applicationSupportDirectory()
        let url = directory.appending(path: "TrainingProgress.sqlite", directoryHint: .notDirectory)
        let connection = try SQLiteDatabase(url: url, isReadOnly: false).open()
        try TrainingProgressSchema(database: connection).prepare()
        return connection
    }
}
