import Foundation
import Security

struct RSAPublicKey {
    private let key: SecKey

    init?(modulus: String, exponent: String) {
        guard
            let modulusBytes = Data(base64URLEncoded: modulus),
            let exponentBytes = Data(base64URLEncoded: exponent),
            let publicKey = SecKeyCreateWithData(
                Self.der(0x30, Self.integer(modulusBytes) + Self.integer(exponentBytes)) as CFData,
                [kSecAttrKeyType: kSecAttrKeyTypeRSA, kSecAttrKeyClass: kSecAttrKeyClassPublic] as CFDictionary,
                nil,
            )
        else {
            return nil
        }
        key = publicKey
    }

    func verifiesRS256(signature: Data, message: Data) -> Bool {
        SecKeyVerifySignature(key, .rsaSignatureMessagePKCS1v15SHA256, message as CFData, signature as CFData, nil)
    }
}

// MARK: - Private

private extension RSAPublicKey {
    static func integer(_ bytes: Data) -> Data {
        let unsigned = Data(bytes.drop { $0 == 0 })
        let requiresPadding = unsigned.first.map { $0 >= 128 } ?? true
        return der(0x02, (requiresPadding ? Data([0]) : Data()) + unsigned)
    }

    static func der(_ tag: UInt8, _ bytes: Data) -> Data {
        var count = bytes.count
        var length = [UInt8]()
        if count < 128 {
            return Data([tag, UInt8(count)]) + bytes
        }
        while count > 0 {
            length.insert(UInt8(truncatingIfNeeded: count), at: 0)
            count >>= 8
        }
        return Data([tag, 0x80 | UInt8(length.count)] + length) + bytes
    }
}
