// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

#if DEBUG
    actor PreviewAgent: StatisticsAgent {
        private let response: @Sendable (StatisticsRequest) -> StatisticsResponse

        init(response: @escaping @Sendable (StatisticsRequest) -> StatisticsResponse) {
            self.response = response
        }

        func restore() async throws -> Bool {
            true
        }

        func signIn(openBrowser: OpenBrowser, onCallbackAccepted: CloseBrowser) async throws {
            await onCallbackAccepted()
        }

        func signOut() async throws {}

        func report(_ request: StatisticsRequest) async throws -> StatisticsResponse {
            if request.history.count >= 2 {
                try await Task.sleep(for: .seconds(2))
            }
            return response(request)
        }
    }
#endif
