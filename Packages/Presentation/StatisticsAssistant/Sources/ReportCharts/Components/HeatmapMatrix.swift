// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

struct HeatmapMatrix: View {
    @Environment(\.locale)
    private var locale

    let heatmap: Heatmap

    var body: some View {
        let span = heatmap.maximum - heatmap.minimum
        let format = FloatingPointFormatStyle<Double>.number.locale(locale)
        SwiftUI.Grid(horizontalSpacing: 5, verticalSpacing: 5) {
            GridRow {
                Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
                ForEach(heatmap.columns, id: \.self) { column in
                    Text(verbatim: column).foregroundStyle(.secondary)
                }
            }
            ForEach(heatmap.rows, id: \.label) { row in
                GridRow {
                    Text(verbatim: row.label)
                        .foregroundStyle(.secondary)
                        .gridColumnAlignment(.leading)
                    ForEach(row.values.indices, id: \.self) { index in
                        let value = row.values[index]
                        let text = value?.formatted(format) ?? "–"
                        let fraction = value.map { ($0 - heatmap.minimum) / span }
                        Text(verbatim: text)
                            .fontWeight(.medium)
                            .padding(.horizontal, 4)
                            .frame(minWidth: 30, maxWidth: .infinity, minHeight: 30)
                            .foregroundStyle(fraction.map(HeatmapPalette.text) ?? .primary)
                            .background {
                                if let fraction {
                                    RoundedRectangle(cornerRadius: 6).fill(HeatmapPalette.fill(fraction))
                                }
                                else {
                                    RoundedRectangle(cornerRadius: 6).strokeBorder(.quaternary)
                                }
                            }
                            .accessibilityLabel(Text(verbatim: "\(row.label), \(heatmap.columns[index])"))
                            .accessibilityValue(Text(verbatim: text))
                    }
                }
            }
        }
        .font(.caption.monospacedDigit())
        .fixedSize(horizontal: false, vertical: true)
    }
}
