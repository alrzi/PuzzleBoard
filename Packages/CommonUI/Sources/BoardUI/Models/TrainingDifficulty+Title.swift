// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation

public extension TrainingDifficulty {
    var trainingTitle: LocalizedStringResource {
        switch self {
        case .easier: .easier
        case .standard: .atMyLevel
        case .harder: .harder
        }
    }
}
