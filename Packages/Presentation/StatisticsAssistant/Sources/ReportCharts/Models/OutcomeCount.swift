// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI

@Schema
package struct OutcomeCount: Generable {
    package let label: String
    @Guide(.minimum(0), .maximum(120))
    package let count: Int

    package init(label: String, count: Int) {
        self.label = label
        self.count = count
    }
}
