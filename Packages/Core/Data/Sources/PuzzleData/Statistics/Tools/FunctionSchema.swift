// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

struct FunctionSchema: Encodable {
    struct Field: Encodable {
        private enum CodingKeys: String, CodingKey {
            case type
            case options = "enum"
        }

        static let string = Self(options: nil)

        let type = "string"
        let options: [String]?

        static func choices(_ type: (some CaseIterable & RawRepresentable<String>).Type) -> Self {
            Self(options: type.allCases.map(\.rawValue))
        }
    }

    static let empty = Self(required: [], properties: [:])

    let type = "object"
    let additionalProperties = false
    let required: [String]
    let properties: [String: Field]

    static func object<Key: CodingKey & CaseIterable>(_ keys: Key.Type, field: (Key) -> Field) -> Self {
        Self(
            required: keys.allCases.map(\.stringValue),
            properties: Dictionary(uniqueKeysWithValues: keys.allCases.map { ($0.stringValue, field($0)) }),
        )
    }
}
