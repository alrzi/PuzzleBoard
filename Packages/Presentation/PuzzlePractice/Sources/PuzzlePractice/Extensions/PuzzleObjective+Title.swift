// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import Domain
import Foundation

extension Puzzle {
    func practiceTitle(in locale: Locale) -> String {
        guard discipline == .chess else {
            return objective.title(for: theme, in: locale)
        }
        var resource = theme.trainingTitle
        resource.locale = locale
        return String(localized: resource)
    }
}

extension PuzzleObjective {
    private func titleResource(for theme: TrainingTheme) -> LocalizedStringResource {
        switch self {
        case let .checkmate(moves): .goalCheckmate(moves)
        case .equality: .goalEquality
        case .advantage: .goalAdvantage
        case .winning: theme.winningGoal
        case .promotion: .goalPromotion
        case .captures(count: nil): .goalMaterial
        case .captures(count: 1): .goalCaptureOne
        case .captures(count: 2): .goalCaptureTwo
        case .captures(count: 3): .goalCaptureThree
        case .captures(count: 4): .goalCaptureFour
        case let .captures(count?): .goalCapture(count)
        case .safeMove: .goalSafeMove
        case .completeLine: .goalCompleteLine
        }
    }

    func title(for theme: TrainingTheme, in locale: Locale) -> String {
        let languages = Bundle.preferredLocalizations(
            from: Bundle.module.localizations,
            forPreferences: [locale.identifier],
        )
        let language = languages.first.map(Locale.init(identifier:)) ?? locale
        var resource = titleResource(for: theme)
        resource.locale = language
        return String(localized: resource)
    }
}

private extension TrainingTheme {
    var winningGoal: LocalizedStringResource {
        switch self {
        case .fork: .goalWinningFork
        case .pin: .goalWinningPin
        case .attack: .goalWinningAttack
        case .defense: .goalWinningDefense
        case .promotion: .goalWinningPromotion
        case .endgame: .goalWinningEndgame
        case .combination, .mate, .capture, .kings, .safety: .goalWinning
        }
    }
}
