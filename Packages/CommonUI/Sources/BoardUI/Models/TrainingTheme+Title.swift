// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation

public extension TrainingTheme {
    var trainingTitle: LocalizedStringResource {
        switch self {
        case .mate: .checkmate
        case .fork: .fork
        case .pin: .pin
        case .attack: .attack
        case .defense: .defense
        case .endgame: .endgame
        case .promotion: .promotion
        case .capture: .capture
        case .combination: .combination
        case .kings: .kingPlay
        case .safety: .safeMove
        }
    }
}
