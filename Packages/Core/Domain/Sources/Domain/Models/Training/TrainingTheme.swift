// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public enum TrainingTheme: String, CaseIterable, Sendable {
    case mate
    case fork
    case pin
    case attack
    case defense
    case endgame
    case promotion
    case capture
    case combination
    case kings
    case safety

    public static func available(in discipline: Discipline) -> [Self] {
        switch discipline {
        case .chess: [.mate, .fork, .pin, .attack, .defense, .endgame, .promotion, .combination]
        case .russian, .international: [.capture, .promotion, .combination, .kings, .safety]
        }
    }
}
