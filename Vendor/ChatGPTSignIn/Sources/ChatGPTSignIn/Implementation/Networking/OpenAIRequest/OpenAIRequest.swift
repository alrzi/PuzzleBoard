import Foundation

protocol OpenAIRequest {
    associatedtype Response

    func makeURLRequest() -> URLRequest
    func response(from data: Data) throws -> Response
}
