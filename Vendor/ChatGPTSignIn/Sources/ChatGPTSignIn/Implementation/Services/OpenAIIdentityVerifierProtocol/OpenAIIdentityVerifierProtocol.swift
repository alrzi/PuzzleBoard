protocol OpenAIIdentityVerifierProtocol: Sendable {
    func subject(in token: String, clientID: String, nonce: String) async throws -> String
}
