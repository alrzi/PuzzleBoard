@testable import ChatGPTSignIn
import ChatGPTSignInAPI
import Foundation
import Testing

@Suite("Browser sign-in and OAuth callback", .timeLimit(.minutes(1)))
@MainActor
struct BrowserSignInTests {
    @Test
    func `browser callback runs on main actor and can be cancelled`() async throws {
        // Given
        let storage = CredentialStoreStub(credentials(expiration: .distantPast))
        let oauth = OAuthStub()
        let client = makeClient(storage: storage, oauth: oauth)
        let (events, continuation) = AsyncStream<URL>.makeStream()

        // When
        let signIn = Task {
            defer { continuation.finish() }
            return try await client.signIn { url in
                MainActor.assertIsolated()
                continuation.yield(url)
            }
        }
        defer { signIn.cancel() }

        // Then
        var iterator = events.makeAsyncIterator()
        let url = try #require(await iterator.next())
        #expect(url.host() == "auth.openai.com")
        #expect(url.path() == "/api/accounts/authorize")
        let query = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems
        let redirect = try #require(query?.first { $0.name == "redirect_uri" }?.value.flatMap(URL.init(string:)))
        #expect(redirect.scheme == "http")
        #expect(redirect.host() == "127.0.0.1")
        #expect(redirect.path() == "/auth/callback")
        #expect((redirect.port ?? 0) > 0)

        await #expect(throws: ChatGPTSignInError.operationInProgress) {
            _ = try await client.signIn { _ in Issue.record("Only one sign-in may open a browser.") }
        }

        // When
        signIn.cancel()

        // Then
        await #expect(throws: CancellationError.self) {
            _ = try await signIn.value
        }
        #expect(storage.credentials?.refreshToken == "saved-refresh-token")
        #expect(await oauth.refreshTokens.isEmpty)
    }

    @Test
    func `sign in accepts the loopback callback before exchanging the code`() async throws {
        // Given
        let storage = CredentialStoreStub(nil)
        var callbackAccepted = false
        var redirectURI: String?
        let oauth = SignInOAuthStub { fields in
            #expect(callbackAccepted)
            #expect(fields["grant_type"] == "authorization_code")
            #expect(fields["client_id"] == "oaiapp_test")
            #expect(fields["code"] == "test-code")
            #expect(fields["redirect_uri"] == redirectURI)
        }
        let client = makeClient(storage: storage, oauth: oauth, identityVerifier: SignInIdentityVerifier())
        let (browserURLs, openBrowser) = AsyncStream<URL>.makeStream()

        // When
        let signIn = Task {
            defer { openBrowser.finish() }
            return try await client.signIn(
                openBrowser: { openBrowser.yield($0) },
                onCallbackAccepted: { callbackAccepted = true },
            )
        }
        defer { signIn.cancel() }

        // Then
        var iterator = browserURLs.makeAsyncIterator()
        let authorizeURL = try #require(await iterator.next())
        let fields = try #require(URLComponents(url: authorizeURL, resolvingAgainstBaseURL: false)?.queryItems)
        let redirect = try #require(fields.first { $0.name == "redirect_uri" }?.value)
        let state = try #require(fields.first { $0.name == "state" }?.value)
        redirectURI = redirect
        var callback = try #require(URLComponents(string: redirect))
        try #require(callback.host == "127.0.0.1")
        callback.queryItems = [
            URLQueryItem(name: "state", value: state),
            URLQueryItem(name: "code", value: "test-code"),
            URLQueryItem(name: "client_id", value: "oaiapp_test"),
        ]
        let callbackURL = try #require(callback.url)

        // When
        let (_, response) = try await URLSession.shared.data(from: callbackURL)

        // Then
        #expect((response as? HTTPURLResponse)?.statusCode == 200)
        #expect(try await signIn.value == ChatGPTAccount(subject: "account-id"))
        #expect(storage.credentials?.clientID == "oaiapp_test")
        #expect(try await client.accessToken() == "new-access-token")
    }
}
