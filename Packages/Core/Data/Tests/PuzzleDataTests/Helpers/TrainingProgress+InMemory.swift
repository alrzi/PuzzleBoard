// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import GRDB
import LoggingAPI
@testable import PuzzleData

func makeInMemoryTrainingDatabase() throws -> DatabaseQueue {
    let database = try DatabaseQueue()
    try TrainingProgressSchema(database: database).prepare()
    return database
}

extension TrainingProgress {
    convenience init(logger: any Logger, database: any DatabaseWriter, widget: WidgetPublication) {
        self.init(logger: logger, connection: { database }, widget: widget)
    }

    static func inMemory() throws -> TrainingProgress {
        try TrainingProgress(logger: DataLoggerSpy(), database: makeInMemoryTrainingDatabase(), widget: .disabled)
    }
}

extension StatisticsQueryExecutor {
    init(database: any DatabaseReader) {
        self.init { database }
    }
}
