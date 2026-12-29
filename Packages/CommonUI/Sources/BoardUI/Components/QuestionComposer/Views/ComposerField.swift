// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

struct ComposerField: View {
    enum Action {
        case hidden
        case send(() -> Void)
        case stop(() -> Void)

        var prompt: LocalizedStringResource {
            switch self {
            case .hidden, .send: .draftPrompt
            case .stop: .followUpPrompt
            }
        }
    }

    @Environment(\.verticalSizeClass)
    private var verticalSizeClass

    @Environment(\.dynamicTypeSize)
    private var typeSize

    @Binding var draft: String
    let questionFocus: FocusState<Bool>.Binding
    let action: Action
    let onRecordTapped: () -> Void

    var body: some View {
        let compact = verticalSizeClass == .compact
        let lines = compact ? 1 : typeSize.isAccessibilitySize ? 2 : 5
        HStack(alignment: .bottom, spacing: 0) {
            TextField(text: $draft, axis: compact ? .horizontal : .vertical) {
                Text(typeSize.isAccessibilitySize ? .shortPrompt : action.prompt)
            }
            .focused(questionFocus)
            .lineLimit(1...lines)
            .textFieldStyle(.plain)
            .padding(.leading, 16)
            .padding(.vertical, compact ? 6 : 11)
            .frame(minHeight: 44)
            .accessibilityLabel(Text(action.prompt))
            .accessibilityIdentifier("chat-input")
            Button(action: onRecordTapped) {
                Label(.recordQuestion, systemImage: SystemSymbol.mic.rawValue)
                    .font(.title3)
                    .imageScale(.small)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(.rect)
            }
            .accessibilityIdentifier("chat-voice")
            switch action {
            case .hidden:
                EmptyView()

            case let .send(onSendTapped):
                ComposerAction(title: .sendQuestion, symbol: .arrowUp, onTapped: onSendTapped)

            case let .stop(onStopTapped):
                ComposerAction(title: .cancelAction, symbol: .stopFill, onTapped: onStopTapped)
            }
        }
    }
}

struct ComposerAction: View {
    let title: LocalizedStringResource
    let symbol: SystemSymbol
    let onTapped: () -> Void

    var body: some View {
        Button(action: onTapped) {
            Label(title, systemImage: symbol.rawValue)
                .font(symbol == .stopFill ? .caption.bold() : .body.bold())
                .foregroundStyle(.white)
                .imageScale(.small)
                .frame(minWidth: 31, minHeight: 31)
                .background(.tint, in: .circle)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(.circle)
        }
    }
}
