struct JSONWebKeySet: Decodable {
    private let keys: [Key]

    func rsaParameters(for keyID: String) -> (modulus: String, exponent: String)? {
        guard
            let key = keys.first(where: { $0.kid == keyID && $0.kty == "RSA" }),
            let modulus = key.n,
            let exponent = key.e
        else {
            return nil
        }
        return (modulus, exponent)
    }

    private struct Key: Decodable {
        let kid: String?
        let kty: String?
        let n: String?
        let e: String?
    }
}
