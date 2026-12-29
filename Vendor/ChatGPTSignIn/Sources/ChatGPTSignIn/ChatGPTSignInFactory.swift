import ChatGPTSignInAPI
import Foundation

public nonisolated enum ChatGPTSignInFactory {
    /// Use the app's display name and a storage namespace that remains stable across releases.
    public static func make(appName: String, storageNamespace: String) -> ChatGPTSignInClient {
        let network = OpenAIHTTPClient(session: URLSession(configuration: .ephemeral))
        let storageService = "\(storageNamespace).ChatGPT"
        return ChatGPTSignInClient(
            implementation: OpenAIChatGPTSignInClient(
                appName: appName,
                credentialStore: ChatGPTCredentialStore(service: storageService),
                identityVerifier: OpenAIIdentityVerifier(network: network),
                oauth: OpenAIOAuthClient(network: network),
                hostIDStorage: UserDefaultsChatGPTHostIDStorage(key: "\(storageService).hostID"),
            ),
        )
    }
}
