// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation

public extension TrainingSeries {
    static var themesTitle: LocalizedStringResource {
        .seriesThemes
    }

    static var reviewTitle: LocalizedStringResource {
        .seriesReview
    }

    static func position(_ number: Int, _ total: Int) -> LocalizedStringResource {
        .seriesPosition(number, total)
    }

    var displayTitle: String {
        if themes.count == TrainingTheme.available(in: discipline).count {
            return String(localized: .seriesAll)
        }
        if themes.count > 2 {
            return String(localized: .seriesCount(themes.count))
        }
        return themes.map { String(localized: $0.trainingTitle) }.joined(separator: " · ")
    }
}
