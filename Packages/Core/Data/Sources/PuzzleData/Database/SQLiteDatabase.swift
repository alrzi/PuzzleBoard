// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation
import GRDB

struct SQLiteDatabase {
    let url: URL
    let isReadOnly: Bool

    func open() throws -> DatabaseQueue {
        var configuration = Configuration()
        configuration.readonly = isReadOnly
        return try DatabaseQueue(path: url.path, configuration: configuration)
    }
}
