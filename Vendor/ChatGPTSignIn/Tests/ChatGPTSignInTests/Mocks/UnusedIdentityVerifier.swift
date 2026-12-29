@testable import ChatGPTSignIn
import ChatGPTSignInAPI
import Testing

struct UnusedIdentityVerifier: OpenAIIdentityVerifierProtocol {
    func subject(in token: String, clientID: String, nonce: String) async throws -> String {
        Issue.record("Restoring a session should skip identity verification.")
        throw ChatGPTSignInError.invalidIdentity
    }
}
