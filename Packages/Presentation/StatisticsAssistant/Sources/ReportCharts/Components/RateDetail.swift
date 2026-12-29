// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import SwiftUI

struct RateDetail: View {
    let text: String

    var body: some View {
        Text(verbatim: text)
            .font(.subheadline.weight(.semibold).monospacedDigit())
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(10)
            .frame(maxWidth: .infinity)
            .background(.tint.opacity(0.12), in: .rect(cornerRadius: 12))
    }
}
