protocol OpenAIOAuthClientProtocol: Sendable {
    func exchange(_ fields: [String: String]) async throws -> OpenAITokenResponse
    func revoke(refreshToken: String, clientID: String) async throws
}
