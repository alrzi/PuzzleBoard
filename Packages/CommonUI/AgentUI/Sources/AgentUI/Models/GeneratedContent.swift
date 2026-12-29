// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

public enum GeneratedContent: Codable, Equatable, Sendable {
    public enum Key: String, Sendable {
        case version
        case root
        case type
        case props
        case slots
        case modifiers
        case kind
    }

    case null
    case boolean(Bool)
    case integer(Int)
    case number(Double)
    case string(String)
    case array([Self])
    case object([String: Self])

    public init(from decoder: Decoder) throws {
        guard decoder.codingPath.count < 128 else {
            throw UIIssue(path: .document, reason: .jsonDepth)
        }
        let value = try decoder.singleValueContainer()
        if value.decodeNil() {
            self = .null
        }
        else if let string = try? value.decode(String.self) {
            self = .string(string)
        }
        else if let object = try? decoder.container(keyedBy: PropertyKey.self) {
            let keys = object.allKeys
            var fields = [String: Self](minimumCapacity: keys.count)
            for key in keys {
                fields[key.stringValue] = try object.decode(Self.self, forKey: key)
            }
            self = .object(fields)
        }
        else if let bool = try? value.decode(Bool.self) {
            self = .boolean(bool)
        }
        else if let int = try? value.decode(Int.self) {
            self = .integer(int)
        }
        else if let number = try? value.decode(Double.self) {
            self = .number(number)
        }
        else if var array = try? decoder.unkeyedContainer() {
            var items: [Self] = []
            while !array.isAtEnd {
                try items.append(array.decode(Self.self))
            }
            self = .array(items)
        }
        else {
            self = try .object(value.decode([String: Self].self))
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .null: try container.encodeNil()
        case let .boolean(value): try container.encode(value)
        case let .integer(value): try container.encode(value)
        case let .number(value): try container.encode(value)
        case let .string(value): try container.encode(value)
        case let .array(value): try container.encode(value)
        case let .object(value): try container.encode(value)
        }
    }

    private static let encoder: JSONEncoder = {
        let writer = JSONEncoder()
        writer.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        return writer
    }()

    package static func decode(_ data: Data) throws -> Self {
        try JSONDecoder().decode(Self.self, from: data)
    }

    public func property<Value: Generable>(_ field: some RawRepresentable<String>) throws(UIIssue) -> Value {
        let name = field.rawValue
        guard case let .object(values) = self else {
            throw UIIssue(path: UIPath(field), reason: .expectedObject)
        }
        do {
            return try Value(values[name] ?? .null)
        }
        catch {
            throw UIIssue.wrapping(error, under: UIPath(field))
        }
    }

    func data() throws -> Data {
        try Self.encoder.encode(self)
    }
}

extension [String: GeneratedContent] {
    subscript(_ key: GeneratedContent.Key) -> GeneratedContent? {
        get { self[key.rawValue] }
        set { self[key.rawValue] = newValue }
    }
}

private struct PropertyKey {
    let stringValue: String
}

extension PropertyKey: CodingKey {
    var intValue: Int? {
        nil
    }

    init?(intValue: Int) {
        nil
    }
}
