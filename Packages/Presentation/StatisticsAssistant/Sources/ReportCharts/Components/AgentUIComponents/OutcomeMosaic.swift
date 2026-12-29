// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import SwiftUI

@Component(
    name: "outcomeMosaic",
    description: "One tile per attempt. Give 2 to 6 disjoint outcomes covering 1 to 120 attempts in total, as counts, not percentages.",
)
package struct OutcomeMosaic: NativeUIComponent, InteractiveElement {
    package let title: String
    @Guide(.minCount(2), .maxCount(6))
    package let values: [OutcomeCount]

    package var body: some View {
        MosaicSelection(mosaic: self)
    }

    package init(title: String, values: [OutcomeCount]) throws(UIIssue) {
        guard (2...6).contains(values.count), Set(values.map(\.label)).count == values.count,
              values.allSatisfy({ (0...120).contains($0.count) }),
              (1...120).contains(values.reduce(0) { $0 + $1.count })
        else {
            throw UIIssue(path: UIPath(Field.values), reason: .distinctOutcomes)
        }
        self.title = title
        self.values = values
    }
}
