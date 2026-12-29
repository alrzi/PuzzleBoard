// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation
import LoggingAPI

struct ReportLogEvent: LogEvent {
    static let module: StaticString = "puzzle_data"
    static let reportFailed = Self("report_failed")
    static let reportAuthenticationRequired = Self("report_authentication_required")
    static let reportAccessUnavailable = Self("report_access_unavailable")
    static let reportInvalid = Self("report_invalid")
    static let reportNetworkFailed = Self("report_network_failed")

    let name: StaticString
    let parameters: [(key: StaticString, value: LogValue)]

    private init(_ name: StaticString) {
        self.name = name
        parameters = []
    }

    static func failure(_ error: any Error) -> Self {
        switch error {
        case StatisticsAgentError.authenticationRequired: .reportAuthenticationRequired
        case StatisticsAgentError.accessUnavailable: .reportAccessUnavailable
        case StatisticsAgentError.invalidReport: .reportInvalid
        case is URLError: .reportNetworkFailed
        default: .reportFailed
        }
    }
}
