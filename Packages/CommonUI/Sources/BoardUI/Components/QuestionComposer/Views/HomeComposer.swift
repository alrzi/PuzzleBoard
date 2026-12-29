// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

public struct HomeComposer: View {
    @Environment(\.dynamicTypeSize)
    private var typeSize

    let onChatTapped: () -> Void
    let onInputTapped: () -> Void
    let onVoiceTapped: () -> Void

    public init(
        onChatTapped: @escaping () -> Void,
        onInputTapped: @escaping () -> Void,
        onVoiceTapped: @escaping () -> Void,
    ) {
        self.onChatTapped = onChatTapped
        self.onInputTapped = onInputTapped
        self.onVoiceTapped = onVoiceTapped
    }

    public var body: some View {
        HStack(spacing: typeSize.isAccessibilitySize ? 8 : 0) {
            Button(action: onChatTapped) {
                Label(.openChat, systemImage: SystemSymbol.ellipsisBubble.rawValue)
                    .font(.title3)
                    .foregroundStyle(.primary)
                    .imageScale(.small)
                    .frame(minWidth: 48, minHeight: 48)
                    .contentShape(.rect)
            }
            .accessibilityIdentifier("home-chat")
            Button(action: onInputTapped) {
                ViewThatFits(in: .horizontal) {
                    Text(.homePrompt).fixedSize()
                    Text(.shortPrompt).fixedSize(horizontal: false, vertical: true)
                }
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                .contentShape(.rect)
            }
            .accessibilityLabel(Text(.homePrompt))
            .accessibilityIdentifier("home-input")
            Button(action: onVoiceTapped) {
                Label(.recordQuestion, systemImage: SystemSymbol.mic.rawValue)
                    .font(.title2)
                    .imageScale(.small)
                    .frame(minWidth: 48, minHeight: 48)
                    .contentShape(.rect)
            }
            .accessibilityIdentifier("home-voice")
        }
        .modifier(QuestionComposerStyle(isHome: true))
    }
}
