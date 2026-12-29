// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

/// A document location or a relative path reported by a component.
public struct UIPath: Hashable, Sendable, CustomStringConvertible {
    private enum Segment: Hashable {
        case document
        case field(String)
        case index(Int)
    }

    public static let document = Self(segments: [.document])
    public static let root = document[.root]
    static let componentCatalog = named("catalog")

    private let segments: [Segment]

    public var description: String {
        var result = ""
        for (offset, segment) in segments.enumerated() {
            switch segment {
            case .document:
                result += "$"

            case let .field(name):
                if offset > 0 {
                    result += "."
                }
                result += name

            case let .index(index):
                result += "[\(index)]"
            }
        }
        return result
    }

    public subscript(_ key: GeneratedContent.Key) -> Self {
        appending(key)
    }

    public subscript(_ index: Int) -> Self {
        Self(segments: segments + [.index(index)])
    }

    public func appending(_ field: some RawRepresentable<String>) -> Self {
        appending(name: field.rawValue)
    }

    func appending(name: String) -> Self {
        Self(segments: segments + [.field(name)])
    }

    func under(_ prefix: Self) -> Self {
        if segments.first == .document {
            return segments.count == 1 ? prefix : self
        }
        return Self(segments: prefix.segments + segments)
    }

    static func named(_ name: String) -> Self {
        Self(segments: [.field(name)])
    }

    static func index(_ index: Int) -> Self {
        Self(segments: [.index(index)])
    }
}

public extension UIPath {
    init(_ field: some RawRepresentable<String>) {
        self = .named(field.rawValue)
    }
}
