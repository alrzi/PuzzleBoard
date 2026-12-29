// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation
import NetworkServiceDomain

struct ChatGPTModelsRequest: ChatGPTRequest, RequestProtocol {
    let accessToken: String
    let method = HTTPMethod.get

    func asURLRequest() throws(RequestConvertibleError) -> URLRequest {
        try request(path: "models")
    }

    func response(from data: Data) throws -> ModelList {
        try JSONCodec.decode(ModelList.self, from: data)
    }

    struct ModelList: Decodable {
        let models: [Entry]

        struct Entry: Decodable {
            let slug: String
            let visibility: String
        }
    }
}
