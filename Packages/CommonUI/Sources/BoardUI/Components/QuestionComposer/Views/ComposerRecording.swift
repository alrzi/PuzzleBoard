// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

struct ComposerRecording: View {
    @Environment(\.verticalSizeClass)
    private var verticalSizeClass

    @Environment(\.dynamicTypeSize)
    private var typeSize

    let transcript: String
    let level: Float
    let onCancelTapped: () -> Void
    let onStopTapped: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            Button(action: onCancelTapped) {
                Label(.cancelVoice, systemImage: SystemSymbol.xmark.rawValue)
                    .imageScale(.small)
                    .frame(minWidth: 44, minHeight: 44)
            }
            if !typeSize.isAccessibilitySize {
                VoiceLevel(level: level)
                    .padding(.trailing, 10)
            }
            if transcript.isEmpty {
                Text(.listening).foregroundStyle(.secondary)
            }
            else {
                Text(verbatim: transcript)
                    .lineLimit(verticalSizeClass == .compact ? 1 : 3)
                    .truncationMode(.head)
                    .padding(.vertical, 8)
            }
            Spacer(minLength: 0)
            ComposerAction(title: .finishVoice, symbol: .arrowUp, onTapped: onStopTapped)
        }
    }
}

private struct VoiceLevel: View {
    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    let level: Float

    var body: some View {
        HStack(spacing: 2) {
            ForEach(0..<7, id: \.self) { index in
                let peak = CGFloat(24 - abs(index - 3) * 6)
                Capsule()
                    .frame(width: 3, height: 4 + peak * (reduceMotion ? 0.65 : CGFloat(level)))
            }
        }
        .foregroundStyle(.tint)
        .animation(reduceMotion ? nil : .easeOut(duration: 0.1), value: level)
        .accessibilityHidden(true)
    }
}
