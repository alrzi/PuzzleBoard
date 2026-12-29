// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

struct QuestionComposerStyle: ViewModifier {
    let isHome: Bool

    func body(content: Content) -> some View {
        content
            .labelStyle(.iconOnly)
            .buttonStyle(.plain)
            .frame(minHeight: isHome ? 48 : 44)
            .padding(isHome ? 5 : 2)
            .background(.regularMaterial, in: .rect(cornerRadius: isHome ? 29 : 24))
            .glassEffect(.regular, in: .rect(cornerRadius: isHome ? 29 : 24))
    }
}
