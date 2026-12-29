import Foundation

package nonisolated protocol ChatGPTSignInSession: AnyObject {
    func restore() async throws -> ChatGPTAccount?
    func signIn(
        openBrowser: @MainActor @Sendable (URL) -> Void,
        onCallbackAccepted: @MainActor @Sendable () -> Void,
    ) async throws -> ChatGPTAccount
    func accessToken() async throws -> String
    func signOut() async throws
}
