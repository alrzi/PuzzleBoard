import ChatGPTSignInAPI
import Foundation
import Security

final class ChatGPTCredentialStore: ChatGPTCredentialStoreProtocol {
    private let service: String
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(service: String) {
        self.service = service
    }

    func load() throws -> ChatGPTCredentials? {
        var query = lookup
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        var result: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        if status == errSecItemNotFound {
            return nil
        }
        guard status == errSecSuccess, let data = result as? Data,
              let credentials = try? decoder.decode(ChatGPTCredentials.self, from: data)
        else {
            throw ChatGPTSignInError.storageFailed
        }
        return credentials
    }

    func save(_ credentials: ChatGPTCredentials) throws {
        guard let data = try? encoder.encode(credentials) else {
            throw ChatGPTSignInError.storageFailed
        }
        let value = [kSecValueData as String: data]
        var status = SecItemUpdate(lookup as CFDictionary, value as CFDictionary)
        if status == errSecItemNotFound {
            var attributes = lookup
            attributes[kSecValueData as String] = data
            attributes[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
            status = SecItemAdd(attributes as CFDictionary, nil)
        }
        guard status == errSecSuccess else {
            throw ChatGPTSignInError.storageFailed
        }
    }

    func delete() throws(ChatGPTSignInError) {
        let status = SecItemDelete(lookup as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw .storageFailed
        }
    }
}

// MARK: - Private

private extension ChatGPTCredentialStore {
    var lookup: [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: "session",
        ]
    }
}
