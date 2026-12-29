struct OpenAITokenResponse: Decodable {
    let accessToken: String
    let refreshToken: String
    let idToken: String?
    let tokenType: String
    let expiresIn: Int
    let scope: String?
}
