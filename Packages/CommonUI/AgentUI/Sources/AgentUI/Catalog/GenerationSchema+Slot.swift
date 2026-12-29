// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public extension GenerationSchema {
    /// Which children a slot accepts, how many it can contain and whether they can have modifiers.
    struct Slot: Sendable {
        static let required = Self(minimum: 1, maximum: nil, allowsModifiers: true, children: nil)
        static let optional = Self(minimum: 0, maximum: nil, allowsModifiers: true, children: nil)

        public let minimum: Int
        public let maximum: Int?
        public let allowsModifiers: Bool
        let children: [any UIElement.Type]?

        var names: [String]? {
            children?.map { component in component.name }.sorted()
        }

        public init(
            minimum: Int,
            maximum: Int?,
            allowsModifiers: Bool,
            children: [any UIElement.Type]?,
        ) {
            self.minimum = minimum
            self.maximum = maximum
            self.allowsModifiers = allowsModifiers
            self.children = children
        }

        func accepts(_ type: any UIElement.Type) -> Bool {
            children?.contains { $0 == type } ?? true
        }
    }
}
