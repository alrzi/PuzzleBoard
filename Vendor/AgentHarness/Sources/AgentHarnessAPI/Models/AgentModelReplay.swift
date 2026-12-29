import Foundation

/// Optional response data that an adapter can replay when it recognizes the format.
public struct AgentModelReplay: Sendable {
    public let format: String
    public let data: Data

    public init(format: String, data: Data) {
        self.format = format
        self.data = data
    }
}
