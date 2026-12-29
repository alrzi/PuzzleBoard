import ChatGPTSignInAPI
import Foundation

struct OpenAIOAuthClient: OpenAIOAuthClientProtocol {
    private let network: OpenAIHTTPClient
    private let decoder: JSONDecoder

    init(network: OpenAIHTTPClient) {
        self.network = network
        decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
    }

    func exchange(_ fields: [String: String]) async throws -> OpenAITokenResponse {
        guard let tokenURL = ChatGPTSignInEndpoints.tokenURL else {
            throw ChatGPTSignInError.invalidIdentity
        }
        let request = OpenAIFormRequest(
            url: tokenURL,
            fields: fields,
        ) { [decoder] in try decoder.decode(OpenAITokenResponse.self, from: $0) }
        return try await network.perform(request)
    }

    func revoke(refreshToken: String, clientID: String) async throws {
        guard let discoveryURL = ChatGPTSignInEndpoints.discoveryURL else {
            throw ChatGPTSignInError.invalidIdentity
        }
        let discoveryRequest = OpenAIJSONRequest<Discovery>(url: discoveryURL)
        let discovery = try await network.perform(discoveryRequest)
        guard ChatGPTSignInEndpoints.acceptsRevocationURL(discovery.revocationEndpoint) else {
            throw ChatGPTSignInError.invalidIdentity
        }
        let revocationRequest = OpenAIFormRequest(
            url: discovery.revocationEndpoint,
            fields: [
                "token": refreshToken,
                "token_type_hint": "refresh_token",
                "client_id": clientID,
            ],
        ) { _ in () }
        try await network.perform(revocationRequest)
    }

    private struct Discovery: Decodable {
        let revocationEndpoint: URL
    }
}
