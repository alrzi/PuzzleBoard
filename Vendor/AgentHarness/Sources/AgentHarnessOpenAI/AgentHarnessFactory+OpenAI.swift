import AgentHarnessAPI
import AgentHarnessOpenAIAPI
import Foundation

public extension AgentHarnessFactory {
    /// The transport keeps the stream open for the duration of the read and closes it on return.
    static func makeOpenAIModel<Bytes: AsyncSequence>(
        namespace: OpenAIToolNamespace? = nil,
        withResponseStream: @escaping (
            Data,
            (Bytes) async throws -> AgentModelResponse,
        ) async throws -> AgentModelResponse,
    ) -> some AgentModel where Bytes.Element == UInt8 {
        let stream = OpenAIResponsesStream()
        return OpenAIResponsesModel(namespace: namespace) { body in
            try await withResponseStream(body) { bytes in
                try await stream.response(from: bytes)
            }
        }
    }
}
