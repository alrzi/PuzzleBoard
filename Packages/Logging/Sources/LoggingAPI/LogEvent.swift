// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public protocol LogEvent: Sendable {
    static var module: StaticString { get }
    var name: StaticString { get }
    var parameters: [(key: StaticString, value: LogValue)] { get }
}
