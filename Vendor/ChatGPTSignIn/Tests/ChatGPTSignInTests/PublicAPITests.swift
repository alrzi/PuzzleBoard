import ChatGPTSignIn
import ChatGPTSignInAPI
import Foundation
import Testing

@Suite("ChatGPT sign-in public API")
struct PublicAPITests {
    @Test
    func `factory returns a client with the public API signatures`() {
        // Given
        let makeClient: (String, String) -> ChatGPTSignInClient = ChatGPTSignInFactory.make

        // When
        let client = makeClient("Sample", "com.example.sample")

        // Then
        let _: () async throws -> ChatGPTAccount? = client.restore
        let _: (@MainActor @Sendable (URL) -> Void) async throws -> ChatGPTAccount = client.signIn
        let _: () async throws -> String = client.accessToken
        let _: () async throws -> Void = client.signOut

        #expect(ChatGPTAccount(subject: "account").subject == "account")
        #expect(ChatGPTSignInError.requestFailed(status: 401) != .sessionExpired)
    }
}
