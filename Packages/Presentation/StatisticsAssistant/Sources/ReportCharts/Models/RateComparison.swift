// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI

@Schema
package struct RateComparison: Generable {
    package let label: String
    package let before: SampleRate
    package let after: SampleRate

    package init(label: String, before: SampleRate, after: SampleRate) {
        self.label = label
        self.before = before
        self.after = after
    }
}
