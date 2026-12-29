// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import SwiftUI

struct PracticeDetails: View {
    @Environment(\.boardPalette)
    private var palette

    struct Message {
        let text: String
        let symbol: SystemSymbol
        let isHint: Bool

        init?(feedback: PracticeFeedback, message: String, hint: String?) {
            if let hint {
                text = hint
                symbol = .lightbulb
                isHint = true
            }
            else {
                guard !feedback.isInitial else {
                    return nil
                }
                text = message
                symbol = feedback.symbol
                isHint = false
            }
        }
    }

    let message: Message?
    let completedRating: Int?

    var body: some View {
        if let message {
            let feedbackColor = completedRating != nil ? palette.accent : Color.primary
            Label(message.text, systemImage: message.symbol.rawValue)
                .foregroundStyle(message.isHint ? palette.hintText : feedbackColor)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier(message.isHint ? "practice-hint" : "practice-feedback")
        }
        if let rating = completedRating {
            Text(.practiceRating(String(rating)))
                .font(.subheadline.monospacedDigit())
                .foregroundStyle(.secondary)
                .accessibilityIdentifier("practice-rating")
        }
    }
}
