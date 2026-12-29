import Foundation

struct DictationTranscript {
    private var completed = ""
    private var current = ""
    private var currentEnd: TimeInterval?

    init() {}

    mutating func update(text: String, start: TimeInterval?, end: TimeInterval?) -> String {
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return [completed, current].filter { !$0.isEmpty }.joined(separator: " ")
        }
        // Partial results revise the current utterance. A result starting after
        // its last word belongs to a new utterance within the same recording.
        if let start, let currentEnd, start >= currentEnd, !current.isEmpty {
            completed = [completed, current].filter { !$0.isEmpty }.joined(separator: " ")
        }
        current = text
        if let start, let end, end > start {
            currentEnd = end
        }
        return [completed, current].filter { !$0.isEmpty }.joined(separator: " ")
    }
}
