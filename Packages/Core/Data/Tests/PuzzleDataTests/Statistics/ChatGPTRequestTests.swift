// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation
@testable import PuzzleData
import Testing

@Suite("ChatGPT requests")
struct ChatGPTRequestTests {
    @Test
    func `models request authorizes a GET and decodes the model list`() throws {
        // Given
        let models = ChatGPTModelsRequest(accessToken: "example")
        let data = Data(#"{"models":[{"slug":"sample","visibility":"list"}]}"#.utf8)

        // When
        let request = try models.asURLRequest()
        let result = try models.response(from: data)

        // Then
        #expect(request.url?.absoluteString == "https://api.openai.com/v1/models")
        #expect(request.httpMethod == "GET")
        #expect(request.httpBody == nil)
        #expect(request.value(forHTTPHeaderField: "Authorization") == "Bearer example")
        #expect(result.models.first?.slug == "sample")
        #expect(result.models.first?.visibility == "list")
    }

    @Test
    func `responses request posts the original JSON and accepts a stream`() throws {
        // Given
        let body = Data(#"{"stream":true}"#.utf8)
        let responses = ChatGPTResponsesRequest(accessToken: "example", body: body)

        // When
        let request = try responses.asURLRequest()

        // Then
        #expect(request.url?.absoluteString == "https://api.openai.com/v1/responses")
        #expect(request.httpMethod == "POST")
        #expect(request.httpBody == body)
        #expect(request.value(forHTTPHeaderField: "Authorization") == "Bearer example")
        #expect(request.value(forHTTPHeaderField: "Content-Type") == "application/json")
        #expect(request.value(forHTTPHeaderField: "Accept") == "text/event-stream")
    }
}
