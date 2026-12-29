// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import SwiftUI

struct StatisticsLogin: View {
    let message: LocalizedStringResource?
    let onSignInTapped: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: SystemSymbol.bubbleLeft.rawValue)
                .font(.largeTitle)
                .foregroundStyle(.tint)
                .accessibilityHidden(true)
            Text(.connectTitle)
                .font(.title2.bold())
            Text(.connectHint)
            if let message {
                Text(message).foregroundStyle(.red)
            }
            Button(.connectAction, action: onSignInTapped)
                .controlSize(.large)
                .buttonStyle(.glassProminent)
                .accessibilityIdentifier("chat-connect")
            Text(.privacyHint)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .multilineTextAlignment(.center)
    }
}
