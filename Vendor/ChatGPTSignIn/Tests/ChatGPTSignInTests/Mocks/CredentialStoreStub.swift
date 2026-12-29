@testable import ChatGPTSignIn
import Synchronization

final class CredentialStoreStub: ChatGPTCredentialStoreProtocol {
    private let storedCredentials: Mutex<ChatGPTCredentials?>

    var credentials: ChatGPTCredentials? {
        storedCredentials.withLock { $0 }
    }

    init(_ credentials: ChatGPTCredentials?) {
        storedCredentials = Mutex(credentials)
    }

    func load() -> ChatGPTCredentials? {
        credentials
    }

    func save(_ credentials: ChatGPTCredentials) {
        storedCredentials.withLock { $0 = credentials }
    }

    func delete() {
        storedCredentials.withLock { $0 = nil }
    }
}
