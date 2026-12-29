// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public enum Discipline: String, CaseIterable, Sendable {
    case chess
    case russian
    case international

    public var supportsEasierExample: Bool {
        self == .chess
    }

    public var size: Int {
        self == .international ? 10 : 8
    }
}
