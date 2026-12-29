import Foundation

struct LoopbackHTTPReply {
    let query: [URLQueryItem]?
    let data: Data

    init(requestLine: Data, expectedState: String) {
        let validatedQuery = String(data: requestLine, encoding: .utf8).flatMap { line in
            Self.callbackQuery(from: line, expectedState: expectedState)
        }
        let status = validatedQuery != nil ? "200 OK" : "404 Not Found"
        let body = validatedQuery != nil ? "The app is finishing sign-in. Please wait." : "Not found."
        let response = "HTTP/1.1 \(status)\r\nContent-Type: text/plain; charset=utf-8\r\n"
            + "Cache-Control: no-store\r\nReferrer-Policy: no-referrer\r\n"
            + "Content-Length: \(body.utf8.count)\r\nConnection: close\r\n\r\n\(body)"
        query = validatedQuery
        data = Data(response.utf8)
    }
}

private extension LoopbackHTTPReply {
    static func callbackQuery(from requestLine: String, expectedState: String) -> [URLQueryItem]? {
        let parts = requestLine.split(separator: " ")
        guard
            parts.count == 3,
            parts[0] == "GET",
            parts[1].hasPrefix("/"),
            let components = URLComponents(string: String(parts[1])),
            components.host == nil,
            components.path == ChatGPTSignInEndpoints.loopbackPath,
            let query = components.queryItems,
            query.filter({ $0.name == "state" }).map(\.value) == [expectedState]
        else {
            return nil
        }
        return query
    }
}
