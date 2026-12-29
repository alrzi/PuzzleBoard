// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI

@Schema
package struct SampleRate: Generable {
    @Guide(.minimum(0))
    package let count: Int
    @Guide(.minimum(1))
    package let total: Int

    var fraction: Double {
        Double(count) / Double(total)
    }

    package init(count: Int, total: Int) {
        self.count = count
        self.total = total
    }

    func validate(at path: UIPath) throws(UIIssue) {
        guard total > 0, (0...total).contains(count) else {
            throw UIIssue(path: path, reason: .sampleCount)
        }
    }
}
