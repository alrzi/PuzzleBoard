// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import Domain
import SwiftUI

struct TopicButton: View {
    @Environment(\.boardPalette)
    private var palette

    @Environment(\.dynamicTypeSize)
    private var typeSize

    @Environment(\.verticalSizeClass)
    private var verticalSizeClass

    @ScaledMetric(relativeTo: .body)
    private var diameter = 54.0

    let theme: TrainingTheme
    let selected: Bool
    let onTapped: () -> Void

    var body: some View {
        let compact = verticalSizeClass == .compact
        let size = min(diameter, compact && !typeSize.isAccessibilitySize ? 42 : 68)
        let row = typeSize >= .xxLarge && (!compact || typeSize.isAccessibilitySize)
        let layout = row
            ? AnyLayout(HStackLayout(spacing: 10))
            : AnyLayout(VStackLayout(spacing: compact ? 4 : 8))
        Button(action: onTapped) {
            layout {
                TopicSymbol(theme: theme)
                    .stroke(style: StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round))
                    .foregroundStyle(selected ? BoardPalette.panel : Color.primary)
                    .padding(7)
                    .frame(width: size, height: size)
                    .background {
                        if selected {
                            Circle().fill(.primary)
                                .shadow(color: .primary.opacity(0.25), radius: 0, y: 3)
                        }
                    }
                    .overlay(alignment: .topTrailing) {
                        if selected, !row {
                            Image(systemName: SystemSymbol.checkmark.rawValue)
                                .font(.caption2.bold())
                                .foregroundStyle(palette.accent)
                                .padding(4)
                                .background(BoardPalette.panel, in: Circle())
                                .offset(x: 8, y: -4)
                                .accessibilityHidden(true)
                        }
                    }
                    .accessibilityHidden(true)
                Text(theme.trainingTitle)
                    .font(.footnote.weight(selected ? .bold : .medium))
                    .frame(maxWidth: row ? .infinity : nil, alignment: .leading)
                    .multilineTextAlignment(row ? .leading : .center)
                    .fixedSize(horizontal: false, vertical: true)
                if row {
                    Image(systemName: SystemSymbol.checkmark.rawValue)
                        .font(.footnote.bold())
                        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                        .foregroundStyle(palette.accent)
                        .opacity(selected ? 1 : 0)
                        .accessibilityHidden(true)
                }
            }
            .padding(.horizontal, row ? 12 : 3)
            .padding(.vertical, compact ? 8 : 14)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
