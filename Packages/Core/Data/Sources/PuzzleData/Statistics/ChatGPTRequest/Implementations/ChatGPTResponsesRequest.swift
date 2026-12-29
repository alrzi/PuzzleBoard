// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation
import NetworkServiceDomain

struct ChatGPTResponsesRequest: ChatGPTRequest {
    let accessToken: String
    let body: Data
    let method = HTTPMethod.post

    func asURLRequest() throws(RequestConvertibleError) -> URLRequest {
        var request = try request(path: "responses")
        request.httpBody = body
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("text/event-stream", forHTTPHeaderField: "Accept")
        return request
    }
}
