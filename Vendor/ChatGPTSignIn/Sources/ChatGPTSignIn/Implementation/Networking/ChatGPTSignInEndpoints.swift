import Foundation
import Network

enum ChatGPTSignInEndpoints {
    private static let issuerScheme = "https"
    private static let issuerHost = "auth.openai.com"
    private static let issuerURL = URL(string: issuer)
    private static let loopbackHost = "127.0.0.1"

    static let issuer = "\(issuerScheme)://\(issuerHost)"
    static let resource = "https://api.openai.com/v1"
    static let authorizeURL = issuerURL?.appending(path: "api/accounts/authorize")
    static let tokenURL = issuerURL?.appending(path: "api/accounts/oauth/token")
    static let discoveryURL = issuerURL?.appending(path: ".well-known/openid-configuration")
    static let jwksURL = issuerURL?.appending(path: ".well-known/jwks.json")

    static let loopbackPath = "/auth/callback"
    static let loopbackEndpoint: NWEndpoint = .hostPort(host: .init(loopbackHost), port: .any)

    static func acceptsRevocationURL(_ url: URL) -> Bool {
        url.scheme == issuerScheme && url.host == issuerHost
    }

    static func loopbackURL(port: UInt16) -> URL? {
        URL(string: "http://\(loopbackHost):\(port)\(loopbackPath)")
    }
}
