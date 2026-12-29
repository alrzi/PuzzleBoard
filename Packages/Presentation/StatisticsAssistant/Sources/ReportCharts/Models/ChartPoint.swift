// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import Foundation

@Schema
package struct ChartPoint: Generable {
    package let label: String
    package let value: Double

    package init(label: String, value: Double) {
        self.label = label
        self.value = value
    }
}

extension [ChartPoint] {
    func validateCategories(at path: UIPath) throws(UIIssue) {
        var labels = Set<String>()
        for (index, point) in enumerated() {
            let label = point.label.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !label.isEmpty, labels.insert(label).inserted else {
                throw UIIssue(path: path[index].appending(ChartPoint.Field.label), reason: .distinctCategory)
            }
        }
    }
}
