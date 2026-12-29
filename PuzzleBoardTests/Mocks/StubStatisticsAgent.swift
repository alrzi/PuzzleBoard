// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation

actor StubStatisticsAgent: StatisticsAgent {
    private var response: Data?

    func respond(with json: String) {
        response = Data(json.utf8)
    }

    func restore() async throws -> Bool {
        response != nil
    }

    func signIn(openBrowser: OpenBrowser, onCallbackAccepted: CloseBrowser) async throws {}

    func signOut() async throws {}

    func report(_: StatisticsRequest) async throws -> StatisticsResponse {
        guard let response else {
            throw StatisticsAgentError.invalidReport
        }
        return .report(response)
    }
}
