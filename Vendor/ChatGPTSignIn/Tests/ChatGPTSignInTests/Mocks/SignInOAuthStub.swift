@testable import ChatGPTSignIn
import Testing

struct SignInOAuthStub: OpenAIOAuthClientProtocol {
    let checkExchange: @MainActor @Sendable ([String: String]) -> Void

    func exchange(_ fields: [String: String]) async throws -> OpenAITokenResponse {
        await checkExchange(fields)
        return OpenAITokenResponse(
            accessToken: "new-access-token",
            refreshToken: "new-refresh-token",
            idToken: "test-id-token",
            tokenType: "Bearer",
            expiresIn: 3600,
            scope: "openid chatgpt.tokens.use.direct",
        )
    }

    func revoke(refreshToken: String, clientID: String) async throws {
        Issue.record("Sign-in should skip revocation.")
    }
}
