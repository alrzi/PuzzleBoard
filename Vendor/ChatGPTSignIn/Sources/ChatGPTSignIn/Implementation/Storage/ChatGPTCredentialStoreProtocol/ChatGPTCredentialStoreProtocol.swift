import ChatGPTSignInAPI

protocol ChatGPTCredentialStoreProtocol: Sendable {
    func load() throws -> ChatGPTCredentials?
    func save(_ credentials: ChatGPTCredentials) throws
    func delete() throws(ChatGPTSignInError)
}
