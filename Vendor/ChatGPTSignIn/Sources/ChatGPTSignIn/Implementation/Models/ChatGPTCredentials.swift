import Foundation

struct ChatGPTCredentials: Codable, Sendable {
    let clientID: String
    let subject: String
    let idToken: String
    let accessToken: String
    let refreshToken: String
    let expiration: Date

    /// Keep persisted keys stable across releases.
    private enum CodingKeys: String, CodingKey {
        case clientID
        case subject
        case idToken
        case accessToken
        case refreshToken
        case expiration
    }
}
