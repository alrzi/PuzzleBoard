// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI

@Schema
package struct RateGroup: Generable {
    package let label: String
    package let rate: SampleRate

    package init(label: String, rate: SampleRate) {
        self.label = label
        self.rate = rate
    }
}
