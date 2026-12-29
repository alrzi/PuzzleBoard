@testable import ChatGPTSignIn
import Testing

struct SignInIdentityVerifier: OpenAIIdentityVerifierProtocol {
    func subject(in token: String, clientID: String, nonce: String) async throws -> String {
        #expect(token == "test-id-token")
        #expect(clientID == "oaiapp_test")
        #expect(!nonce.isEmpty)
        return "account-id"
    }
}
