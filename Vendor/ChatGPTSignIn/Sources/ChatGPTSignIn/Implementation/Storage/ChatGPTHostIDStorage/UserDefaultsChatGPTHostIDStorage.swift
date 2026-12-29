import Foundation

final class UserDefaultsChatGPTHostIDStorage: ChatGPTHostIDStorage {
    private let key: String

    var hostID: String {
        get { UserDefaults.standard.string(forKey: key) ?? "" }
        set { UserDefaults.standard.set(newValue, forKey: key) }
    }

    init(key: String) {
        self.key = key
    }
}
