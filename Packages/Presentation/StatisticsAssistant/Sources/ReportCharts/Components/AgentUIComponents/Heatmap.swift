// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import SwiftUI

@Component(
    name: "heatmap",
    description: "Compare two dimensions using a fixed scale. Supply one value per column in each row and null for missing observations.",
)
package struct Heatmap: NativeUIComponent {
    @Guide(.description("Include the unit and subject of the comparison."))
    package let title: String
    @Guide(.minCount(1), .maxCount(24))
    package let columns: [String]
    @Guide(.minCount(1), .maxCount(31))
    package let rows: [HeatmapRow]
    package let minimum: Double
    package let maximum: Double

    package var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            AnalyticsHeading(title: title)
            ViewThatFits(in: .horizontal) {
                HeatmapMatrix(heatmap: self)
                ScrollView(.horizontal) {
                    HeatmapMatrix(heatmap: self)
                }
            }
            HStack {
                Text(minimum, format: .number)
                LinearGradient(
                    colors: [HeatmapPalette.low, HeatmapPalette.high],
                    startPoint: .leading,
                    endPoint: .trailing,
                )
                .frame(height: 5)
                .clipShape(Capsule())
                Text(maximum, format: .number)
            }
            .font(.caption.monospacedDigit())
            .foregroundStyle(.secondary)
        }
    }

    package init(
        title: String,
        columns: [String],
        rows: [HeatmapRow],
        minimum: Double,
        maximum: Double,
    ) throws(UIIssue) {
        guard minimum < maximum, (maximum - minimum).isFinite else {
            throw UIIssue(path: UIPath(Field.maximum), reason: .increasingRange)
        }
        guard (1...24).contains(columns.count), Set(columns).count == columns.count else {
            throw UIIssue(path: UIPath(Field.columns), reason: .distinctColumns)
        }
        guard (1...31).contains(rows.count), Set(rows.map(\.label)).count == rows.count else {
            throw UIIssue(path: UIPath(Field.rows), reason: .distinctRows)
        }
        let scale = minimum...maximum
        for (index, row) in rows.enumerated() {
            guard row.values.count == columns.count else {
                throw UIIssue(
                    path: UIPath(Field.rows)[index].appending(HeatmapRow.Field.values),
                    reason: .columnEntries,
                )
            }
            let invalidOffset = row.values.firstIndex { value in
                guard let value else {
                    return false
                }
                return !scale.contains(value)
            }
            if let invalidOffset {
                throw UIIssue(
                    path: UIPath(Field.rows)[index].appending(HeatmapRow.Field.values)[invalidOffset],
                    reason: .heatmapScale,
                )
            }
        }
        self.title = title
        self.columns = columns
        self.rows = rows
        self.minimum = minimum
        self.maximum = maximum
    }
}

enum HeatmapPalette {
    static let low = Color(red: 0.9, green: 0.97, blue: 0.96)
    static let high = Color(red: 0, green: 0.32, blue: 0.37)

    static func fill(_ fraction: Double) -> Color {
        low.mix(with: high, by: fraction)
    }

    static func text(_ fraction: Double) -> Color {
        fraction >= 0.72 ? .white : .black
    }
}
