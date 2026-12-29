import Foundation

struct OpenAIJSONRequest<Response: Decodable>: OpenAIRequest {
    private let url: URL
    private let decoder: JSONDecoder

    init(url: URL) {
        self.url = url
        decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
    }

    func makeURLRequest() -> URLRequest {
        URLRequest(url: url)
    }

    func response(from data: Data) throws -> Response {
        try decoder.decode(Response.self, from: data)
    }
}
