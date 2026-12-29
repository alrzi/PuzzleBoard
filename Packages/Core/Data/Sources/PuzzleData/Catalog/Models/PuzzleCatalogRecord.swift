// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import GRDB

struct PuzzleCatalogRecord: TableRecord {
    static let databaseTableName = "puzzle"

    enum Columns: String, ColumnExpression {
        case id
        case discipline
        case rating
        case payload
        case fen
        case moves
        case themes
    }

    static let draughtsTheme = hasOne(
        DraughtsThemeRecord.self,
        using: ForeignKey([DraughtsThemeRecord.Columns.id], to: [Columns.id]),
    )
}

struct DraughtsThemeRecord: TableRecord {
    static let databaseTableName = "draughts_training_theme"

    enum Columns: String, ColumnExpression {
        case id
        case theme
    }
}

struct PuzzleCatalogTotals: TableRecord {
    static let databaseTableName = "catalog_stats"

    enum Columns: String, ColumnExpression {
        case discipline
        case total
    }
}
