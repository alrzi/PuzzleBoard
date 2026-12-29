@testable import ChatGPTSignIn
import ChatGPTSignInAPI
import Synchronization

final class HostIDStorageStub: ChatGPTHostIDStorage {
    private let value = Mutex("")

    var hostID: String {
        get { value.withLock { $0 } }
        set { value.withLock { $0 = newValue } }
    }
}
