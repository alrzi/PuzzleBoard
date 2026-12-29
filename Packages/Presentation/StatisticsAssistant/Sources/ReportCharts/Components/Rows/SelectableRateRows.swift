// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import SwiftUI

struct SelectableRateRows<Value, Label: View>: View {
    @State private var selected = 0

    let values: [Value]
    let detailTitle: (Value) -> String
    let valueDescription: (Value) -> String
    @ViewBuilder let label: (Value) -> Label

    var body: some View {
        ForEach(values.indices, id: \.self) { index in
            let value = values[index]
            Button {
                selected = index
            } label: {
                label(value)
                    .font(.subheadline.monospacedDigit())
                    .background(.primary.opacity(selected == index ? 0.06 : 0), in: .rect(cornerRadius: 10))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(selected == index ? .isSelected : [])
            .accessibilityValue(Text(verbatim: valueDescription(value)))
        }
        if values.indices.contains(selected) {
            let value = values[selected]
            RateDetail(text: "\(detailTitle(value)) · \(valueDescription(value))")
        }
    }
}
