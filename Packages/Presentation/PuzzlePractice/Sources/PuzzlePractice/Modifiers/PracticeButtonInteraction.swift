// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

struct PracticeButtonInteraction: ViewModifier {
    let canTap: Bool
    let isLoading: Bool

    func body(content: Content) -> some View {
        content
            .disabled(!canTap && !isLoading)
            .allowsHitTesting(!isLoading)
            .accessibilityRespondsToUserInteraction(false, isEnabled: isLoading)
    }
}
