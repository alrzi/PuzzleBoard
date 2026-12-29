import ChatGPTSignInAPI
import CryptoKit
import Foundation

final nonisolated class OpenAIChatGPTSignInClient: ChatGPTSignInSession {
    private let appName: String
    private let credentialStore: any ChatGPTCredentialStoreProtocol
    private let identityVerifier: any OpenAIIdentityVerifierProtocol
    private let oauth: any OpenAIOAuthClientProtocol
    private let hostIDStorage: any ChatGPTHostIDStorage
    private var credentials: ChatGPTCredentials?
    private var pendingRefresh: PendingRefresh?
    private var sessionVersion: UUID? = UUID()

    init(
        appName: String,
        credentialStore: any ChatGPTCredentialStoreProtocol,
        identityVerifier: any OpenAIIdentityVerifierProtocol,
        oauth: any OpenAIOAuthClientProtocol,
        hostIDStorage: any ChatGPTHostIDStorage,
    ) {
        self.appName = appName
        self.credentialStore = credentialStore
        self.identityVerifier = identityVerifier
        self.oauth = oauth
        self.hostIDStorage = hostIDStorage
    }

    func restore() async throws -> ChatGPTAccount? {
        try await currentCredentials().map { ChatGPTAccount(subject: $0.subject) }
    }

    func signIn(
        openBrowser: @MainActor @Sendable (URL) -> Void,
        onCallbackAccepted: @MainActor @Sendable () -> Void,
    ) async throws -> ChatGPTAccount {
        try beginSessionChange()
        defer { sessionVersion = UUID() }
        _ = await pendingRefresh?.finish(apply: applyRefresh)
        try Task.checkCancellation()
        let attempt = prepareAuthorizationAttempt()
        let callback = try await startAuthorization(for: attempt, openBrowser: openBrowser)
        try Task.checkCancellation()
        let (token, clientID) = try await handleCallbackAndExchangeCode(
            callback,
            for: attempt,
            onCallbackAccepted: onCallbackAccepted,
        )
        let validatedCredentials = try await validateIDTokenAndPlanPermission(token, clientID: clientID, for: attempt)
        try Task.checkCancellation()
        try credentialStore.save(validatedCredentials)
        credentials = validatedCredentials
        return ChatGPTAccount(subject: validatedCredentials.subject)
    }

    func signOut() async throws {
        try beginSessionChange()
        defer { sessionVersion = UUID() }
        _ = await pendingRefresh?.finish(apply: applyRefresh)
        try Task.checkCancellation()
        if let stored = try credentials ?? credentialStore.load() {
            try await oauth.revoke(refreshToken: stored.refreshToken, clientID: stored.clientID)
        }
        try credentialStore.delete()
        credentials = nil
    }

    func accessToken() async throws -> String {
        guard let current = try await currentCredentials() else {
            throw ChatGPTSignInError.sessionExpired
        }
        return current.accessToken
    }

    private final class PendingRefresh {
        private let previous: ChatGPTCredentials
        private let request: Task<OpenAITokenResponse, Error>
        private var result: Result<ChatGPTCredentials, Error>?

        init(previous: ChatGPTCredentials, oauth: any OpenAIOAuthClientProtocol) {
            self.previous = previous
            let fields = [
                "grant_type": "refresh_token",
                "client_id": previous.clientID,
                "refresh_token": previous.refreshToken,
                "resource": ChatGPTSignInEndpoints.resource,
            ]
            request = Task { try await oauth.exchange(fields) }
        }

        func finish(
            apply: (Result<OpenAITokenResponse, Error>, ChatGPTCredentials) throws -> ChatGPTCredentials,
        ) async -> Result<ChatGPTCredentials, Error> {
            let response = await request.result
            if let result {
                return result
            }
            let settled = Result { try apply(response, previous) }
            result = settled
            return settled
        }
    }
}

// MARK: - Private

private extension OpenAIChatGPTSignInClient {
    func availableSessionVersion() throws -> UUID {
        try Task.checkCancellation()
        guard let sessionVersion else {
            throw ChatGPTSignInError.operationInProgress
        }
        return sessionVersion
    }

    func beginSessionChange() throws {
        _ = try availableSessionVersion()
        sessionVersion = nil
    }

    func currentCredentials() async throws -> ChatGPTCredentials? {
        let version = try availableSessionVersion()
        guard let stored = try credentials ?? credentialStore.load() else {
            return nil
        }
        credentials = stored
        let refresh: PendingRefresh
        if let pendingRefresh {
            refresh = pendingRefresh
        }
        else {
            guard stored.expiration.timeIntervalSinceNow <= 30 else {
                return stored
            }
            refresh = PendingRefresh(previous: stored, oauth: oauth)
            pendingRefresh = refresh
        }
        let result = await refresh.finish(apply: applyRefresh)
        guard try availableSessionVersion() == version else {
            throw ChatGPTSignInError.sessionExpired
        }
        return try result.get()
    }

    func applyRefresh(
        _ response: Result<OpenAITokenResponse, Error>,
        previous: ChatGPTCredentials,
    ) throws -> ChatGPTCredentials {
        defer { pendingRefresh = nil }
        let token: OpenAITokenResponse
        do {
            token = try response.get()
        }
        catch let ChatGPTSignInError.requestFailed(status) where status == 400 || status == 401 {
            try credentialStore.delete()
            credentials = nil
            throw ChatGPTSignInError.sessionExpired
        }
        let updated = try makeCredentials(
            token,
            clientID: previous.clientID,
            subject: previous.subject,
            idToken: previous.idToken,
            allowsOmittedScope: true,
        )
        try credentialStore.save(updated)
        credentials = updated
        return updated
    }

    func prepareAuthorizationAttempt() -> AuthorizationAttempt {
        var hostID = hostIDStorage.hostID
        if hostID.isEmpty {
            hostID = "urn:uuid:\(UUID().uuidString.lowercased())"
            hostIDStorage.hostID = hostID
        }
        let state = UUID().uuidString
        let nonce = UUID().uuidString
        let codeVerifier = UUID().uuidString + UUID().uuidString
        let codeChallenge = Data(SHA256.hash(data: Data(codeVerifier.utf8))).base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
        return AuthorizationAttempt(
            hostID: hostID,
            state: state,
            nonce: nonce,
            codeVerifier: codeVerifier,
            codeChallenge: codeChallenge,
            previousCredentials: credentials,
        )
    }

    func startAuthorization(
        for attempt: AuthorizationAttempt,
        openBrowser: @MainActor @Sendable (URL) -> Void,
    ) async throws -> (redirect: URL, query: [URLQueryItem]) {
        guard
            let authorizeURL = ChatGPTSignInEndpoints.authorizeURL,
            let baseAuthorization = URLComponents(url: authorizeURL, resolvingAgainstBaseURL: false)
        else {
            throw ChatGPTSignInError.callbackFailed
        }

        return try await LoopbackCallback(state: attempt.state).receive(timeout: .seconds(300)) { redirect in
            var authorize = baseAuthorization
            var fields = [
                "client_id": attempt.previousCredentials?.clientID ?? "dynamic_agent_client",
                "ext_agent_host_id": attempt.hostID,
                "response_type": "code",
                "redirect_uri": redirect.absoluteString,
                "scope": "openid profile email offline_access resource.invoke chatgpt.tokens.use.direct",
                "resource": ChatGPTSignInEndpoints.resource,
                "state": attempt.state,
                "nonce": attempt.nonce,
                "code_challenge_method": "S256",
                "code_challenge": attempt.codeChallenge,
            ]
            if let previous = attempt.previousCredentials {
                fields["id_token_hint"] = previous.idToken
            }
            else {
                fields["agent_name_hint"] = appName
            }
            authorize.queryItems = fields.map { URLQueryItem(name: $0.key, value: $0.value) }
            guard let url = authorize.url else {
                throw ChatGPTSignInError.callbackFailed
            }
            await openBrowser(url)
        }
    }

    func handleCallbackAndExchangeCode(
        _ callback: (redirect: URL, query: [URLQueryItem]),
        for attempt: AuthorizationAttempt,
        onCallbackAccepted: @MainActor @Sendable () -> Void,
    ) async throws -> (token: OpenAITokenResponse, clientID: String) {
        if callback.query.contains(where: { $0.name == "error" }) {
            throw ChatGPTSignInError.accessDenied
        }
        let clientID = callback.query.first { $0.name == "client_id" }?.value ?? attempt.previousCredentials?
            .clientID
        guard
            let code = callback.query.first(where: { $0.name == "code" })?.value, !code.isEmpty,
            let clientID, clientID.hasPrefix("oaiapp_"),
            attempt.previousCredentials.map({ $0.clientID == clientID }) ?? true
        else {
            throw ChatGPTSignInError.callbackFailed
        }

        await onCallbackAccepted()
        try Task.checkCancellation()
        let token = try await oauth.exchange([
            "grant_type": "authorization_code",
            "client_id": clientID,
            "code": code,
            "code_verifier": attempt.codeVerifier,
            "redirect_uri": callback.redirect.absoluteString,
            "resource": ChatGPTSignInEndpoints.resource,
        ])
        return (token, clientID)
    }

    func validateIDTokenAndPlanPermission(
        _ token: OpenAITokenResponse,
        clientID: String,
        for attempt: AuthorizationAttempt,
    ) async throws -> ChatGPTCredentials {
        guard let idToken = token.idToken else {
            throw ChatGPTSignInError.invalidIdentity
        }
        let subject = try await identityVerifier.subject(in: idToken, clientID: clientID, nonce: attempt.nonce)
        guard attempt.previousCredentials.map({ $0.subject == subject }) ?? true else {
            throw ChatGPTSignInError.invalidIdentity
        }
        return try makeCredentials(token, clientID: clientID, subject: subject, idToken: idToken)
    }

    func makeCredentials(
        _ token: OpenAITokenResponse,
        clientID: String,
        subject: String,
        idToken: String,
        allowsOmittedScope: Bool = false,
    ) throws(ChatGPTSignInError) -> ChatGPTCredentials {
        let grantsPlanUsage = token.scope.map { $0.split(separator: " ").contains("chatgpt.tokens.use.direct") }
        guard
            token.tokenType.lowercased() == "bearer", !token.accessToken.isEmpty,
            !token.refreshToken.isEmpty, token.expiresIn > 0,
            grantsPlanUsage ?? allowsOmittedScope
        else {
            throw .planUnavailable
        }
        return ChatGPTCredentials(
            clientID: clientID,
            subject: subject,
            idToken: idToken,
            accessToken: token.accessToken,
            refreshToken: token.refreshToken,
            expiration: Date().addingTimeInterval(TimeInterval(token.expiresIn)),
        )
    }
}
