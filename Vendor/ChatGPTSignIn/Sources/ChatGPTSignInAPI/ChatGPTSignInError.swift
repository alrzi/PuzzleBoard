import Foundation

public enum ChatGPTSignInError: Error, Equatable, Sendable {
    case callbackFailed
    case accessDenied
    case invalidIdentity
    case planUnavailable
    case sessionExpired
    case storageFailed
    case requestFailed(status: Int)
    case invalidResponse
    case networkUnavailable(URLError.Code)
    case operationInProgress
}
