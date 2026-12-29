@testable import ChatGPTSignIn
import ChatGPTSignInAPI
import Foundation
import Synchronization
import Testing

@MainActor
func credentials(expiration: Date) -> ChatGPTCredentials {
    ChatGPTCredentials(
        clientID: "oaiapp_example",
        subject: "account-id",
        idToken: "saved-id-token",
        accessToken: "saved-access-token",
        refreshToken: "saved-refresh-token",
        expiration: expiration,
    )
}

@MainActor
func makeClient(storage: CredentialStoreStub, oauth: any OpenAIOAuthClientProtocol) -> ChatGPTSignInClient {
    makeClient(storage: storage, oauth: oauth, identityVerifier: UnusedIdentityVerifier())
}

@MainActor
func makeClient(
    storage: CredentialStoreStub,
    oauth: any OpenAIOAuthClientProtocol,
    identityVerifier: any OpenAIIdentityVerifierProtocol,
) -> ChatGPTSignInClient {
    ChatGPTSignInClient(
        implementation: OpenAIChatGPTSignInClient(
            appName: "Test app",
            credentialStore: storage,
            identityVerifier: identityVerifier,
            oauth: oauth,
            hostIDStorage: HostIDStorageStub(),
        ),
    )
}
