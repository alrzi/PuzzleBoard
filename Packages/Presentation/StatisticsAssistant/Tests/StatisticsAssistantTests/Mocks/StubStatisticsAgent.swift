// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation

actor StubStatisticsAgent: StatisticsAgent {
    private var signOutError: StatisticsAgentError?
    private var simulateBrowser = false
    var formats: [StatisticsReportFormat] = []
    var connected = false
    var questions: [String] = []
    var contexts: [[StatisticsExchange]] = []
    var response: StatisticsResponse =
        .report(Data(#"{"version":1,"root":{"type":"answer","props":{"headline":"Result"}}}"#.utf8))

    func waitForLogin() {
        simulateBrowser = true
    }

    func respond(with json: String) {
        response = .report(Data(json.utf8))
    }

    func invalidateReport() {
        response = .report(Data())
    }

    func restore() async throws -> Bool {
        connected
    }

    func signIn(openBrowser: OpenBrowser, onCallbackAccepted: CloseBrowser) async throws {
        if simulateBrowser, let url = URL(string: "https://example.org") {
            await openBrowser(url)
            try await Task.sleep(for: .seconds(10))
        }
        await onCallbackAccepted()
        connected = true
    }

    func failSignOut(with error: StatisticsAgentError) {
        signOutError = error
    }

    func signOut() async throws {
        if let signOutError {
            throw signOutError
        }
        connected = false
    }

    func report(_ request: StatisticsRequest) async throws -> StatisticsResponse {
        formats.append(request.format)
        contexts.append(request.history)
        questions.append(request.question)
        return response
    }
}
