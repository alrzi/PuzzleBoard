// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import SwiftUI

struct PracticeActionLabel: View {
    let title: LocalizedStringResource
    let compactTitle: LocalizedStringResource
    let symbol: SystemSymbol
    let isLoading: Bool

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 5) {
                PracticeActionGlyph(symbol: symbol, isLoading: isLoading)
                Text(title)
            }
            .fixedSize()
            VStack(spacing: 3) {
                PracticeActionGlyph(symbol: symbol, isLoading: isLoading)
                Text(compactTitle)
                    .font(.footnote.weight(.semibold))
                    .multilineTextAlignment(.center)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(.tint)
        .frame(maxWidth: .infinity, minHeight: 32)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(isLoading ? Text(.inProgress) : Text(verbatim: ""))
    }
}
