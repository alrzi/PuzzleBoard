public enum AgentRunError: Error {
    case modelResponseFailed(code: String?)
    case roundLimitReached
    case underlying(any Error)
}
