// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import LoggingAPI

struct ConversationLogEvent: LogEvent {
    static let module: StaticString = "statistics_assistant"
    static let replyCatalogFailed = Self("reply_catalog_failed")
    static let replyDecodingFailed = Self("reply_decode_failed")

    let name: StaticString
    let parameters: [(key: StaticString, value: LogValue)]

    private init(_ name: StaticString) {
        self.name = name
        parameters = []
    }
}
