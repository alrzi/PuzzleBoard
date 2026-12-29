// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import SwiftUI

struct PracticeSidePanel: ViewModifier {
    let navigationInset: CGFloat
    let discipline: Discipline
    let showsNavigation: Bool
    let isLandscape: Bool

    func body(content: Content) -> some View {
        content
            .frame(
                maxWidth: isLandscape ? .infinity : nil,
                maxHeight: isLandscape ? .infinity : nil,
                alignment: .topLeading,
            )
            .padding(.top, navigationInset)
    }
}
