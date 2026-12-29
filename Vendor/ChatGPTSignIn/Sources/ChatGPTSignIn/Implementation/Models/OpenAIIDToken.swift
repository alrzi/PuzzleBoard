import ChatGPTSignInAPI
import Foundation

struct OpenAIIDToken {
    private let claims: Claims

    let header: Header
    let signedMessage: Data
    let signature: Data

    var subject: String {
        claims.subject
    }

    init(_ token: String, decoder: JSONDecoder) throws(ChatGPTSignInError) {
        let parts = token.split(separator: ".", omittingEmptySubsequences: false)
        guard
            parts.count == 3,
            let headerData = Data(base64URLEncoded: parts[0]),
            let claimsData = Data(base64URLEncoded: parts[1]),
            let signatureData = Data(base64URLEncoded: parts[2]),
            let decodedHeader = try? decoder.decode(Header.self, from: headerData),
            let decodedClaims = try? decoder.decode(Claims.self, from: claimsData)
        else {
            throw .invalidIdentity
        }
        header = decodedHeader
        claims = decodedClaims
        signedMessage = Data((parts[0] + "." + parts[1]).utf8)
        signature = signatureData
    }

    func validateClaims(expectedIssuer: String, clientID: String, nonce: String, now: Date) throws(ChatGPTSignInError) {
        guard
            claims.issuer == expectedIssuer,
            claims.nonce == nonce,
            !claims.subject.isEmpty,
            claims.expiration > now.timeIntervalSince1970,
            claims.audience.contains(clientID),
            claims.audience.count == 1 || claims.authorizedParty == clientID
        else {
            throw .invalidIdentity
        }
    }

    struct Header: Decodable {
        let algorithm: String
        let keyID: String

        private enum CodingKeys: String, CodingKey {
            case algorithm = "alg"
            case keyID = "kid"
        }
    }

    private struct Claims: Decodable {
        let issuer: String
        let nonce: String
        let subject: String
        let expiration: Double
        let audience: [String]
        let authorizedParty: String?

        private enum CodingKeys: String, CodingKey {
            case issuer = "iss"
            case nonce
            case subject = "sub"
            case expiration = "exp"
            case audience = "aud"
            case authorizedParty = "azp"
        }

        init(from decoder: any Decoder) throws {
            let values = try decoder.container(keyedBy: CodingKeys.self)
            issuer = try values.decode(String.self, forKey: .issuer)
            nonce = try values.decode(String.self, forKey: .nonce)
            subject = try values.decode(String.self, forKey: .subject)
            expiration = try values.decode(Double.self, forKey: .expiration)
            if let singleAudience = try? values.decode(String.self, forKey: .audience) {
                audience = [singleAudience]
            }
            else {
                audience = try values.decode([String].self, forKey: .audience)
            }
            authorizedParty = try? values.decode(String.self, forKey: .authorizedParty)
        }
    }
}
