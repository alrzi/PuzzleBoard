import Foundation

public enum AgentContent: Sendable {
    case text(Text)
    case image(Image)

    public var textValue: String? {
        guard case let .text(text) = self else {
            return nil
        }
        return text.value
    }

    public struct Text: Sendable {
        public let value: String

        public init(value: String) {
            self.value = value
        }
    }

    public struct Image: Sendable {
        public let data: Data
        public let mediaType: String

        public init(data: Data, mediaType: String) {
            self.data = data
            self.mediaType = mediaType
        }
    }
}
