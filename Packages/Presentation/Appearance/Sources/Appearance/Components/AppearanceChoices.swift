// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import Domain
import SwiftUI

struct AppearanceChoices: View {
    @Environment(\.verticalSizeClass)
    private var verticalSizeClass

    @Environment(\.dynamicTypeSize)
    private var typeSize

    let title: LocalizedStringResource
    let selection: BoardTheme?
    let showsBoard: Bool
    let onOptionSelected: (BoardTheme) -> Void

    var body: some View {
        let isCompact = verticalSizeClass == .compact && !typeSize.isAccessibilitySize
        VStack(alignment: .leading, spacing: isCompact ? 6 : 10) {
            AppearanceChoiceHeader(title: title, selection: selection)
            Group {
                if isCompact {
                    ScrollViewReader { proxy in
                        ScrollView(.horizontal) {
                            HStack(spacing: 0) {
                                ForEach(BoardTheme.allCases, id: \.self) { theme in
                                    AppearanceOption(
                                        theme: theme,
                                        isSelected: selection == theme,
                                        showsBoard: showsBoard,
                                        onOptionSelected: onOptionSelected,
                                    )
                                    .frame(width: 52)
                                }
                            }
                            .padding(.horizontal, 6)
                        }
                        .onChange(of: selection, initial: true) { _, theme in
                            if let theme {
                                proxy.scrollTo(theme)
                            }
                        }
                    }
                }
                else {
                    let columns = Array(repeating: GridItem(.flexible(minimum: 44), spacing: 0), count: 5)
                    LazyVGrid(columns: columns, spacing: 4) {
                        ForEach(BoardTheme.allCases, id: \.self) { theme in
                            AppearanceOption(
                                theme: theme,
                                isSelected: selection == theme,
                                showsBoard: showsBoard,
                                onOptionSelected: onOptionSelected,
                            )
                        }
                    }
                    .frame(minWidth: 0, maxWidth: .infinity)
                    .padding(.horizontal, 6)
                }
            }
            .padding(.vertical, isCompact ? 4 : 8)
            .background(BoardPalette.panel, in: RoundedRectangle(cornerRadius: 16))
        }
    }
}

private struct AppearanceChoiceHeader: View {
    let title: LocalizedStringResource
    let selection: BoardTheme?

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack {
                Text(title).font(.headline).fixedSize()
                Spacer()
                Text(selection?.title ?? .matchTheme).foregroundStyle(.secondary).fixedSize()
            }
            .fixedSize(horizontal: false, vertical: true)
            VStack(alignment: .leading) {
                Text(title).font(.headline)
                Text(selection?.title ?? .matchTheme).foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

private struct AppearanceOption: View {
    let theme: BoardTheme
    let isSelected: Bool
    let showsBoard: Bool
    let onOptionSelected: (BoardTheme) -> Void

    var body: some View {
        Button {
            onOptionSelected(theme)
        } label: {
            AppearanceSwatch(
                sample: BoardPalette(theme: theme, accentOverride: nil),
                showsBoard: showsBoard,
                isSelected: isSelected,
            )
            .frame(maxWidth: .infinity, minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(showsBoard ? .boardTheme : .accentColor)
        .accessibilityValue(Text(theme.title))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier((showsBoard ? "theme-" : "accent-") + theme.rawValue)
    }
}
