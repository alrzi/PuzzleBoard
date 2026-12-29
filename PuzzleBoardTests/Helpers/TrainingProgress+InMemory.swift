// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import GRDB
import LoggingAPI
@testable import PuzzleData

extension TrainingProgress {
    convenience init(logger: any Logger, database: any DatabaseWriter, widget: WidgetPublication) {
        self.init(logger: logger, connection: { database }, widget: widget)
    }

    static func inMemory() throws -> TrainingProgress {
        let database = try DatabaseQueue()
        try TrainingProgressSchema(database: database).prepare()
        return TrainingProgress(logger: FlowTestLogger(), database: database, widget: .disabled)
    }
}
