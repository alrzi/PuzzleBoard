// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public extension GenerationSchema {
    /// The expected value, presence and validation rules for one property.
    struct Property: Sendable {
        public enum Rule: Equatable, Sendable {
            case minimum(Double)
            case maximum(Double)
            case minCount(Int)
            case maxCount(Int)
            case description(String)
            case action
            case flag
        }

        public private(set) var valueSchema: GenerationSchema.Value
        public let isRequired: Bool
        public let rules: [Rule]

        public init(_ type: (some Generable).Type, _ rules: Rule...) {
            valueSchema = type.valueSchema
            isRequired = !type.isOptional
            self.rules = rules
        }

        package func restricted(actions: Set<String>?, flags: Set<String>?) -> Self {
            let allowed = rules.compactMap { rule -> Set<String>? in
                switch rule {
                case .action: actions
                case .flag: flags
                default: nil
                }
            }
            guard let first = allowed.first else {
                return self
            }
            var choices = allowed.dropFirst().reduce(first) { $0.intersection($1) }
            if case let .choices(original) = valueSchema {
                choices.formIntersection(original)
            }
            var restricted = self
            restricted.valueSchema = .choices(choices.sorted())
            return restricted
        }
    }
}
