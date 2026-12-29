// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

struct JSONKeys: Decodable {
    private struct IgnoredValue: Decodable {
        init(from _: any Decoder) {}
    }

    let names: Set<String>

    init(from decoder: any Decoder) throws {
        names = try Set([String: IgnoredValue](from: decoder).keys)
    }

    func requireOnly(_ keys: (some CodingKey & CaseIterable).Type) throws(DecodingError) {
        guard names.isSubset(of: keys.allCases.map(\.stringValue)) else {
            throw DecodingError.dataCorrupted(.init(codingPath: [], debugDescription: "Unexpected property"))
        }
    }
}
