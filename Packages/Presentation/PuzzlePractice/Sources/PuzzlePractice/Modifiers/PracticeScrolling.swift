// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

struct PracticeScrolling: ViewModifier {
    @State private var viewportHeight: CGFloat?

    let enabled: Bool

    func body(content: Content) -> some View {
        if enabled {
            ScrollView {
                content.frame(minHeight: viewportHeight, alignment: .top)
            }
            .scrollBounceBehavior(.basedOnSize)
            .onGeometryChange(for: CGFloat.self, of: { $0.size.height }) { height in
                viewportHeight = height
            }
        }
        else {
            content
        }
    }
}
