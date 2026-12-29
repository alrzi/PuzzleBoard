// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

enum JSONCodec {
    private static let decoder = JSONDecoder()
    private static let encoder = JSONEncoder()

    static func decode<Value: Decodable>(_ type: Value.Type, from data: Data) throws -> Value {
        try decoder.decode(type, from: data)
    }

    static func encode(_ value: some Encodable) throws -> Data {
        try encoder.encode(value)
    }

    static func string(_ value: some Encodable) throws -> String {
        guard let text = try String(data: encode(value), encoding: .utf8) else {
            throw CocoaError(.fileReadInapplicableStringEncoding)
        }
        return text
    }
}
