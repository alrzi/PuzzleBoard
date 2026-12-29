import ChatGPTSignInAPI
import Foundation

final class OpenAIIdentityVerifier: OpenAIIdentityVerifierProtocol {
    private let network: OpenAIHTTPClient
    private let decoder = JSONDecoder()

    init(network: OpenAIHTTPClient) {
        self.network = network
    }

    func subject(in token: String, clientID: String, nonce: String) async throws -> String {
        let idToken = try OpenAIIDToken(token, decoder: decoder)
        guard idToken.header.algorithm == "RS256" else {
            throw ChatGPTSignInError.invalidIdentity
        }
        try idToken.validateClaims(
            expectedIssuer: ChatGPTSignInEndpoints.issuer,
            clientID: clientID,
            nonce: nonce,
            now: Date(),
        )

        let document = try await loadKeySet()
        guard
            let parameters = document.rsaParameters(for: idToken.header.keyID),
            let key = RSAPublicKey(modulus: parameters.modulus, exponent: parameters.exponent),
            key.verifiesRS256(signature: idToken.signature, message: idToken.signedMessage)
        else {
            throw ChatGPTSignInError.invalidIdentity
        }
        return idToken.subject
    }
}

// MARK: - Private

private extension OpenAIIdentityVerifier {
    func loadKeySet() async throws -> JSONWebKeySet {
        guard let url = ChatGPTSignInEndpoints.jwksURL else {
            throw ChatGPTSignInError.invalidIdentity
        }
        do {
            let request = OpenAIJSONRequest<JSONWebKeySet>(url: url)
            return try await network.perform(request)
        }
        catch ChatGPTSignInError.requestFailed {
            throw ChatGPTSignInError.invalidIdentity
        }
    }
}
