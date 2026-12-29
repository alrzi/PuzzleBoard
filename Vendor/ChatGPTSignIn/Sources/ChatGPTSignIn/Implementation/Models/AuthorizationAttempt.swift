struct AuthorizationAttempt {
    let hostID: String
    let state: String
    let nonce: String
    let codeVerifier: String
    let codeChallenge: String
    let previousCredentials: ChatGPTCredentials?
}
