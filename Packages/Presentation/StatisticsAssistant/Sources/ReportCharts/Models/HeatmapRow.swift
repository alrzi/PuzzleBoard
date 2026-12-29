// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI

@Schema
package struct HeatmapRow: Generable {
    package let label: String
    @Guide(.minCount(1), .maxCount(24), .description("One number per column. Use null for missing data, not zero."))
    package let values: [Double?]

    package init(label: String, values: [Double?]) {
        self.label = label
        self.values = values
    }
}
