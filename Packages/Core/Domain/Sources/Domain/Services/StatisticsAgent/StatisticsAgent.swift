// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

public protocol StatisticsAgent: StatisticsSession {
    typealias OpenBrowser = @MainActor @Sendable (URL) -> Void
    typealias CloseBrowser = @MainActor @Sendable () -> Void

    func signIn(openBrowser: OpenBrowser, onCallbackAccepted: CloseBrowser) async throws
    func signOut() async throws
    func report(_ request: StatisticsRequest) async throws -> StatisticsResponse
}
