// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import Domain
import SwiftUI

struct ThemeGrid: View {
    static let rowHeight: CGFloat = 114

    @Environment(\.colorScheme)
    private var colorScheme

    @Environment(\.dynamicTypeSize)
    private var typeSize

    @Environment(\.verticalSizeClass)
    private var verticalSizeClass

    let draft: SeriesDraft
    let inventory: TrainingInventory
    let onThemeTapped: (TrainingTheme) -> Void
    let onAllTapped: () -> Void

    var body: some View {
        let themes = draft.available
        let total = draft.selectable(in: inventory).count
        let compact = verticalSizeClass == .compact
        let columns = typeSize.isAccessibilitySize || (!compact && typeSize >= .xxLarge) ? 1 : 3
        let middle = columns == 1 ? 0 : themes.count / 2
        Grid(horizontalSpacing: 0, verticalSpacing: 0) {
            ForEach(0..<(themes.count + 1) / columns, id: \.self) { row in
                GridRow {
                    ForEach(0..<columns, id: \.self) { column in
                        let index = row * columns + column
                        if index == middle {
                            Button(action: onAllTapped) {
                                VStack(spacing: 4) {
                                    Text(TrainingSeries.position(draft.themes.count, total))
                                        .font(.title2.bold())
                                    Text(draft.themes.count == total ? .setupClear : .setupAll)
                                        .font(.footnote.weight(.semibold))
                                }
                                .multilineTextAlignment(.center)
                                .minimumScaleFactor(0.8)
                                .padding(6)
                                .frame(maxWidth: .infinity, minHeight: 72, maxHeight: .infinity)
                                .background(BoardPalette.panel)
                                .contentShape(.rect)
                            }
                            .buttonStyle(.plain)
                            .disabled(total == 0)
                            .accessibilityIdentifier("setup-all")
                        }
                        else {
                            let theme = themes[index < middle ? index : index - 1]
                            let count = inventory.counts[theme, default: 0]
                            let detail: LocalizedStringResource = inventory.isPartial
                                ? .setupPartial(count)
                                : .inventoryCount(count)
                            TopicButton(theme: theme, selected: draft.themes.contains(theme)) {
                                onThemeTapped(theme)
                            }
                            .frame(minHeight: compact ? 78 : Self.rowHeight)
                            .disabled(count == 0)
                            .opacity(count == 0 ? 0.45 : 1)
                            .accessibilityValue(Text(detail))
                            .accessibilityIdentifier("setup-topic-\(theme.rawValue)")
                            .background(theme.tint.opacity(colorScheme == .light ? 0.15 : 0.23))
                        }
                    }
                }
            }
        }
        .background(BoardPalette.panel)
        .clipShape(.rect(cornerRadius: 22))
    }
}

private extension TrainingTheme {
    var tint: Color {
        switch self {
        case .fork, .capture: BoardPalette.cardGreen
        case .pin, .kings: BoardPalette.cardOrange
        case .mate, .safety: BoardPalette.cardPurple
        case .attack: .red
        case .defense: .blue
        case .combination: .teal
        case .endgame: .indigo
        case .promotion: .pink
        }
    }
}
