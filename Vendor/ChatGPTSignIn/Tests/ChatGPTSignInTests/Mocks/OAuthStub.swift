@testable import ChatGPTSignIn
import ChatGPTSignInAPI

actor OAuthStub: OpenAIOAuthClientProtocol {
    private let error: ChatGPTSignInError?
    private let beforeRefresh: (@Sendable () async -> Void)?

    private(set) var refreshTokens: [String] = []
    private(set) var revokedClientID: String?
    private(set) var revokedRefreshToken: String?

    init() {
        self.init(error: nil, beforeRefresh: nil)
    }

    init(error: ChatGPTSignInError?, beforeRefresh: (@Sendable () async -> Void)?) {
        self.error = error
        self.beforeRefresh = beforeRefresh
    }

    func exchange(_ fields: [String: String]) async throws -> OpenAITokenResponse {
        refreshTokens.append(fields["refresh_token"] ?? "")
        await beforeRefresh?()
        await Task.yield()
        if let error {
            throw error
        }
        return OpenAITokenResponse(
            accessToken: "new-access-token",
            refreshToken: "new-refresh-token",
            idToken: nil,
            tokenType: "Bearer",
            expiresIn: 3600,
            scope: nil,
        )
    }

    func revoke(refreshToken: String, clientID: String) async throws {
        revokedRefreshToken = refreshToken
        revokedClientID = clientID
    }
}
