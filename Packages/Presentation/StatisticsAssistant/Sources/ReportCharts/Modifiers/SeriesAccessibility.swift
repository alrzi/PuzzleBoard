// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

struct SeriesAccessibility: ViewModifier {
    @Environment(\.locale)
    private var locale

    let values: [Double]

    func body(content: Content) -> some View {
        let numbers = values.map { $0.formatted(.number.locale(locale)) }
        content.accessibilityValue(Text(verbatim: numbers.joined(separator: ", ")))
    }
}
