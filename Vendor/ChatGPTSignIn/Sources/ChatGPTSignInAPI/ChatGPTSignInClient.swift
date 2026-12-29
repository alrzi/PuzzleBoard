import Foundation

/// Owns one active ChatGPT session. Use one client per storage namespace from a single actor.
public final nonisolated class ChatGPTSignInClient {
    private let implementation: any ChatGPTSignInSession

    package init(implementation: any ChatGPTSignInSession) {
        self.implementation = implementation
    }

    /// Loads the saved session and refreshes it when needed. Returns nil if no session is saved.
    public func restore() async throws -> ChatGPTAccount? {
        try await implementation.restore()
    }

    /// Presents the supplied URL in a browser. Treat the URL as sensitive and keep it out of logs.
    /// Cancel the calling task when the user closes the browser.
    public func signIn(openBrowser: @MainActor @Sendable (URL) -> Void) async throws -> ChatGPTAccount {
        try await signIn(openBrowser: openBrowser) {}
    }

    /// Calls `onCallbackAccepted` after validating the callback and before exchanging the authorization code.
    /// The app can dismiss the browser from this callback and continue awaiting sign-in.
    public func signIn(
        openBrowser: @MainActor @Sendable (URL) -> Void,
        onCallbackAccepted: @MainActor @Sendable () -> Void,
    ) async throws -> ChatGPTAccount {
        try await implementation.signIn(openBrowser: openBrowser, onCallbackAccepted: onCallbackAccepted)
    }

    /// Returns a bearer token for eligible OpenAI API requests, refreshing it when needed.
    public func accessToken() async throws -> String {
        try await implementation.accessToken()
    }

    /// Revokes the renewable session and clears the local credentials after revocation succeeds.
    public func signOut() async throws {
        try await implementation.signOut()
    }
}
