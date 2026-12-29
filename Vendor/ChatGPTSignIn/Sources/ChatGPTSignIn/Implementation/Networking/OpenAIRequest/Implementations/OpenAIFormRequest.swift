import Foundation

struct OpenAIFormRequest<Response>: OpenAIRequest {
    let url: URL
    let fields: [String: String]
    let decode: @Sendable (Data) throws -> Response

    func response(from data: Data) throws -> Response {
        try decode(data)
    }

    func makeURLRequest() -> URLRequest {
        var form = URLComponents()
        form.queryItems = fields.map { URLQueryItem(name: $0.key, value: $0.value) }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.httpBody = Data((form.percentEncodedQuery ?? "").replacingOccurrences(of: "+", with: "%2B").utf8)
        return request
    }
}
