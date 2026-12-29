// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import SwiftUI

struct AnalyticsHeading: View {
    let title: String

    var body: some View {
        Text(verbatim: title)
            .font(.headline)
            .accessibilityAddTraits(.isHeader)
    }
}
