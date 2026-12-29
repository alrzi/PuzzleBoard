// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import SwiftUI

struct PracticeOptionButton: View {
    let title: LocalizedStringResource
    let compactTitle: LocalizedStringResource
    let symbol: SystemSymbol
    let isLoading: Bool
    let canTap: Bool
    let onTapped: () -> Void

    var body: some View {
        Button(action: onTapped) {
            PracticeActionLabel(
                title: title,
                compactTitle: compactTitle,
                symbol: symbol,
                isLoading: isLoading,
            )
        }
        .fixedSize(horizontal: false, vertical: true)
        .buttonStyle(.glass)
        .tint(.primary)
        .buttonBorderShape(.capsule)
        .modifier(PracticeButtonInteraction(canTap: canTap, isLoading: isLoading))
    }
}
