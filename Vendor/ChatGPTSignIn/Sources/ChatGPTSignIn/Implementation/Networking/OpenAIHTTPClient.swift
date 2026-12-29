import ChatGPTSignInAPI
import Foundation

struct OpenAIHTTPClient {
    private let session: URLSession

    init(session: URLSession) {
        self.session = session
    }

    func perform<Request: OpenAIRequest>(_ request: Request) async throws -> Request.Response {
        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: request.makeURLRequest())
        }
        catch URLError.cancelled {
            throw CancellationError()
        }
        catch let error as URLError {
            throw ChatGPTSignInError.networkUnavailable(error.code)
        }
        catch {
            throw ChatGPTSignInError.invalidResponse
        }

        try Task.checkCancellation()
        guard let http = response as? HTTPURLResponse else {
            throw ChatGPTSignInError.invalidResponse
        }
        guard (200..<300).contains(http.statusCode) else {
            throw ChatGPTSignInError.requestFailed(status: http.statusCode)
        }
        do {
            return try request.response(from: data)
        }
        catch {
            throw ChatGPTSignInError.invalidResponse
        }
    }
}
