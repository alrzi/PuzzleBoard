// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import GRDB

struct TrainingProgressSchema {
    private let database: any DatabaseWriter

    init(database: any DatabaseWriter) {
        self.database = database
    }

    func prepare() throws {
        var migrator = DatabaseMigrator()
        migrator.registerMigration("createTrainingProgress", foreignKeyChecks: .immediate) { db in
            try db.create(table: "training_attempt", options: .ifNotExists) { table in
                table.primaryKey("sequence", .integer)
                table.column("discipline", .text).notNull()
                table.column("puzzle_id", .text).notNull()
                table.column("rating", .integer).notNull()
                table.column("theme", .text).notNull()
                table.column("outcome", .text).notNull()
                table.column("occurred_at", .real).notNull()
            }

            let isCompletion = Column("outcome") != TrainingOutcome.skipped.rawValue
            try db.create(
                index: "training_attempt_history",
                on: "training_attempt",
                columns: ["discipline", "sequence"],
                options: .ifNotExists,
            )
            try db.create(
                index: "training_attempt_unique_completion",
                on: "training_attempt",
                columns: ["discipline", "puzzle_id"],
                options: [.unique, .ifNotExists],
                condition: isCompletion,
            )
            try db.create(
                index: "training_attempt_completion_date",
                on: "training_attempt",
                columns: ["occurred_at", "discipline"],
                options: .ifNotExists,
                condition: isCompletion,
            )
            try db.create(table: "training_draft", options: .ifNotExists) { table in
                table.primaryKey("discipline", .text)
                table.column("puzzle_id", .text).notNull()
            }
        }
        migrator.registerMigration("addTrainingAttemptMistakeCount") { db in
            try db.alter(table: "training_attempt") { table in
                table.add(column: "mistake_count", .integer).notNull().defaults(to: 0)
            }
        }
        migrator.registerMigration("addTrainingEvents") { db in
            try db.create(table: "training_run") { table in
                table.primaryKey("id", .text)
                table.column("discipline", .text).notNull()
                table.column("puzzle_id", .text).notNull()
                table.column("rating", .integer).notNull()
                table.column("theme", .text).notNull()
                table.column("difficulty", .text).notNull()
                table.column("is_replay", .boolean).notNull()
            }
            try db.create(table: "training_event") { table in
                table.primaryKey("sequence", .integer)
                table.column("session_id", .text).notNull().indexed()
                table.column("run_id", .text).notNull().indexed().references("training_run", onDelete: .cascade)
                table.column("kind", .text).notNull()
                table.column("occurred_at", .real).notNull().indexed()
                table.column("active_seconds", .real).notNull()
                table.column("session_seconds", .real).notNull()
                table.column("thinking_seconds", .real)
                table.column("mistakes", .integer).notNull()
                table.column("move_number", .integer)
                table.column("piece", .text)
                table.column("origin", .text)
                table.column("destination", .text)
                table.column("promotion", .text)
                table.column("outcome", .text)
                table.column("selected_difficulty", .text)
                table.column("selected_theme", .text)
            }
        }
        try migrator.migrate(database)
    }
}
