// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

struct MosaicSelection: View {
    @Environment(\.locale)
    private var locale

    @State private var selected: Int?
    @Environment(\.dynamicTypeSize)
    private var typeSize

    let mosaic: OutcomeMosaic

    var body: some View {
        let colors: [Color] = [.teal, .indigo, .orange, .gray, .pink, .purple]
        let tiles = mosaic.values.indices.flatMap { Array(repeating: $0, count: mosaic.values[$0].count) }
        let columns = min(12, tiles.count)
        VStack(alignment: .leading, spacing: 12) {
            AnalyticsHeading(title: mosaic.title)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: columns), spacing: 4) {
                ForEach(tiles.indices, id: \.self) { index in
                    let group = tiles[index]
                    RoundedRectangle(cornerRadius: 4)
                        .fill(colors[group])
                        .opacity(selected == nil || selected == group ? 1 : 0.18)
                        .aspectRatio(1, contentMode: .fit)
                }
            }
            .frame(maxWidth: CGFloat(columns * 25))
            .frame(maxWidth: .infinity)
            .accessibilityHidden(true)
            let legend = GridItem(.adaptive(minimum: typeSize.isAccessibilitySize ? 220 : 125), spacing: 6)
            LazyVGrid(columns: [legend], spacing: 4) {
                ForEach(mosaic.values.indices, id: \.self) { index in
                    let item = mosaic.values[index]
                    Button {
                        selected = selected == index ? nil : index
                    } label: {
                        HStack(spacing: 5) {
                            RoundedRectangle(cornerRadius: 3).fill(colors[index]).frame(width: 10, height: 10)
                            Text(verbatim: item.label)
                            Spacer(minLength: 0)
                            Text(item.count, format: .number).bold()
                        }
                        .font(.footnote.monospacedDigit())
                        .padding(.horizontal, 6)
                        .frame(minHeight: 44)
                        .background(.primary.opacity(selected == index ? 0.07 : 0), in: .rect(cornerRadius: 9))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selected == index ? .isSelected : [])
                    .accessibilityValue(Text(verbatim: SampleRate(count: item.count, total: tiles.count)
                            .percent(in: locale)))
                }
            }
            let item = mosaic.values[selected.flatMap { mosaic.values.indices.contains($0) ? $0 : nil } ?? 0]
            let rate = SampleRate(count: item.count, total: tiles.count)
            RateDetail(text: "\(item.label) · \(rate.ratio(in: locale)) · \(rate.percent(in: locale))")
        }
        .frame(minWidth: 0, maxWidth: .infinity)
    }
}
