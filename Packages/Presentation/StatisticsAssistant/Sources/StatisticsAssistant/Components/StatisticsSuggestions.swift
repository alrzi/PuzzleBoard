// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

struct StatisticsSuggestions: View {
    private static let prompts: [LocalizedStringResource] = [
        .capabilitiesPrompt, .voiceExample, .compareWeeks, .chartExample, .improvement,
    ]

    @Environment(\.verticalSizeClass)
    private var verticalSizeClass

    let onSuggestionTapped: (String) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(.chatWelcome)
                    .font(.title2.bold())
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("chat-welcome")
                    .padding(.bottom, 4)
                ForEach(Self.prompts, id: \.key) { prompt in
                    Suggestion(title: prompt, onTapped: onSuggestionTapped)
                }
                Text(.chatNotice)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.top, 4)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, verticalSizeClass == .compact ? 8 : 20)
        }
        .scrollDismissesKeyboard(verticalSizeClass == .compact ? .immediately : .interactively)
        .defaultScrollAnchor(.center, for: .alignment)
    }
}

private struct Suggestion: View {
    let title: LocalizedStringResource
    let onTapped: (String) -> Void

    var body: some View {
        Button {
            onTapped(String(localized: title))
        } label: {
            Text(title)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(.background, in: .rect(cornerRadius: 16))
        }
    }
}
