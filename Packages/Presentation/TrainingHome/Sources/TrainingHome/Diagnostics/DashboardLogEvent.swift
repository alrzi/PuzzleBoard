// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import LoggingAPI

struct DashboardLogEvent: LogEvent {
    static let module: StaticString = "training_home"
    let name: StaticString = "dashboard_load_failed"
    let parameters: [(key: StaticString, value: LogValue)] = []
}
