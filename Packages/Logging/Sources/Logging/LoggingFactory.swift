// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import LoggingAPI
import struct OSLog.Logger

public enum LoggingFactory {
    public static func make(subsystem: String) -> any LoggingAPI.Logger {
        SystemLogger(output: Logger(subsystem: subsystem, category: "diagnostics"))
    }
}
