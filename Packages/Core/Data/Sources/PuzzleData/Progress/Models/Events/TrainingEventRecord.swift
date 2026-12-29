// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import GRDB

struct TrainingEventRecord: PersistableRecord {
    static let databaseTableName = "training_event"

    enum Columns: String, ColumnExpression {
        case sessionID = "session_id"
        case runID = "run_id"
        case occurredAt = "occurred_at"
        case activeSeconds = "active_seconds"
        case sessionSeconds = "session_seconds"
        case thinkingSeconds = "thinking_seconds"
        case mistakes
        case kind
        case moveNumber = "move_number"
        case piece
        case origin
        case destination
        case promotion
        case selectedDifficulty = "selected_difficulty"
        case selectedTheme = "selected_theme"
        case outcome
    }

    let event: TrainingEvent

    func encode(to container: inout PersistenceContainer) {
        container[Columns.sessionID] = event.sessionID.uuidString
        container[Columns.runID] = event.run.id.uuidString
        container[Columns.occurredAt] = event.date.timeIntervalSince1970
        container[Columns.activeSeconds] = event.activeSeconds
        container[Columns.sessionSeconds] = event.sessionSeconds
        container[Columns.thinkingSeconds] = event.thinkingSeconds
        container[Columns.mistakes] = event.mistakes
        switch event.action {
        case .started:
            container[Columns.kind] = "started"

        case let .move(move):
            container[Columns.kind] = move.result.rawValue
            container[Columns.moveNumber] = move.number
            container[Columns.piece] = move.piece.rawValue
            container[Columns.origin] = coordinate(move.from)
            container[Columns.destination] = coordinate(move.to)
            container[Columns.promotion] = move.promotion?.rawValue

        case let .hint(number):
            container[Columns.kind] = "hint"
            container[Columns.moveNumber] = number

        case let .reveal(number):
            container[Columns.kind] = "reveal"
            container[Columns.moveNumber] = number

        case let .history(direction):
            container[Columns.kind] = direction == .backward ? "backward" : "forward"

        case let .selection(selection):
            container[Columns.kind] = "selection"
            container[Columns.selectedDifficulty] = selection.difficulty.rawValue
            container[Columns.selectedTheme] = selection.theme?.rawValue

        case .paused:
            container[Columns.kind] = "paused"

        case .resumed:
            container[Columns.kind] = "resumed"

        case .exited:
            container[Columns.kind] = "exited"

        case let .solved(outcome):
            container[Columns.kind] = "solved"
            container[Columns.outcome] = outcome.rawValue

        case .skipped:
            container[Columns.kind] = "skipped"
        }
    }

    private func coordinate(_ square: Square) -> String? {
        let files = Array("abcdefghij")
        let range = 0..<event.run.discipline.size
        guard range.contains(square.row), range.contains(square.column), files.indices.contains(square.column) else {
            return nil
        }
        return "\(files[square.column])\(event.run.discipline.size - square.row)"
    }
}
