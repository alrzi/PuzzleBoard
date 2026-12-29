// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation
import NetworkServiceDomain

protocol ChatGPTRequest: RequestConvertible {
    var accessToken: String { get }
    var method: HTTPMethod { get }
}

extension ChatGPTRequest {
    func request(path: String) throws(RequestConvertibleError) -> URLRequest {
        guard let base = URL(string: "https://api.openai.com/v1") else {
            throw .malformedURLString
        }
        var request = URLRequest(url: base.appending(path: path))
        request.httpMethod = method.rawValue
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
        return request
    }
}
