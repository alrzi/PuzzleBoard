@testable import ChatGPTSignIn
import ChatGPTSignInAPI
import Foundation
import Testing

@Suite("Stored sessions and token refresh")
@MainActor
struct SessionCompatibilityTests {
    @Test
    func `signing out revokes and clears the saved session`() async throws {
        // Given
        let storage = CredentialStoreStub(credentials(expiration: .distantFuture))
        let oauth = OAuthStub()
        let client = makeClient(storage: storage, oauth: oauth)

        #expect(try await client.restore() == ChatGPTAccount(subject: "account-id"))
        #expect(try await client.accessToken() == "saved-access-token")
        #expect(await oauth.refreshTokens.isEmpty)

        // When
        try await client.signOut()

        // Then
        #expect(await oauth.revokedClientID == "oaiapp_example")
        #expect(await oauth.revokedRefreshToken == "saved-refresh-token")
        #expect(try await client.restore() == nil)
        #expect(try await makeClient(storage: storage, oauth: oauth).restore() == nil)
    }

    @Test
    func `shares refresh and saves rotated token when scope is omitted`() async throws {
        // Given
        let storage = CredentialStoreStub(credentials(expiration: .distantPast))
        let oauth = OAuthStub()
        let client = makeClient(storage: storage, oauth: oauth)

        // When
        let first = Task { try await client.accessToken() }
        let second = Task { try await client.accessToken() }
        let tokens = try await [first.value, second.value]

        // Then
        #expect(tokens == ["new-access-token", "new-access-token"])
        #expect(await oauth.refreshTokens == ["saved-refresh-token"])
        #expect(storage.credentials?.refreshToken == "new-refresh-token")
        #expect(storage.credentials?.idToken == "saved-id-token")
        #expect(try await makeClient(storage: storage, oauth: oauth).accessToken() == "new-access-token")
    }

    @Test
    func `clears rejected refresh and returns session expired`() async throws {
        // Given
        let storage = CredentialStoreStub(credentials(expiration: .distantPast))
        let oauth = OAuthStub(error: .requestFailed(status: 401), beforeRefresh: nil)
        let client = makeClient(storage: storage, oauth: oauth)

        // When
        await #expect(throws: ChatGPTSignInError.sessionExpired) {
            _ = try await client.accessToken()
        }

        // Then
        #expect(storage.credentials == nil)
        #expect(try await client.restore() == nil)
    }

    @Test(.timeLimit(.minutes(1)))
    func `sign out during refresh revokes the new token and rejects the waiting request`() async throws {
        // Given
        let (started, notifyStarted) = AsyncStream<Void>.makeStream()
        let (permission, releaseRefresh) = AsyncStream<Void>.makeStream()
        defer { releaseRefresh.finish() }

        let storage = CredentialStoreStub(credentials(expiration: .distantPast))
        let oauth = OAuthStub(error: nil) {
            notifyStarted.yield(())
            var iterator = permission.makeAsyncIterator()
            _ = await iterator.next()
        }
        let client = makeClient(storage: storage, oauth: oauth)

        // When
        let token = Task { try await client.accessToken() }
        defer { token.cancel() }

        var iterator = started.makeAsyncIterator()
        _ = await iterator.next()
        Task { releaseRefresh.finish() }
        try await client.signOut()

        // Then
        switch await token.result {
        case let .failure(error as ChatGPTSignInError):
            #expect(error == .operationInProgress || error == .sessionExpired)

        default:
            Issue.record("The pending token request should fail when sign-out supersedes its session.")
        }
        #expect(await oauth.refreshTokens == ["saved-refresh-token"])
        #expect(await oauth.revokedRefreshToken == "new-refresh-token")
        #expect(storage.credentials == nil)
        #expect(try await client.restore() == nil)
    }
}
