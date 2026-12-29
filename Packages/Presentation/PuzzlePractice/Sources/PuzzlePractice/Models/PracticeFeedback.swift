// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import Foundation

enum PracticeFeedback {
    case initial
    case selected
    case incorrect
    case jump
    case nextMove
    case complete(String)

    var isInitial: Bool {
        if case .initial = self {
            return true
        }
        return false
    }

    var message: String {
        switch self {
        case .initial: String(localized: .feedbackInitial)
        case .selected: String(localized: .feedbackSelected)
        case .incorrect: String(localized: .feedbackIncorrect)
        case .jump: String(localized: .feedbackJump)
        case .nextMove: String(localized: .feedbackNextMove)
        case let .complete(explanation): explanation
        }
    }

    var symbol: SystemSymbol {
        switch self {
        case .incorrect: .arrowUturnBackwardCircle
        case .nextMove, .complete: .checkmarkCircle
        case .initial, .selected, .jump: .handTap
        }
    }
}
