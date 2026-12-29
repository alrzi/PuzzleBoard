// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import Domain
import SwiftUI

struct AppearanceSettings: View {
    let theme: BoardTheme
    let accent: BoardTheme?
    let onThemeSelected: (BoardTheme) -> Void
    let onAccentSelected: (BoardTheme?) -> Void
    let isCompact: Bool

    var body: some View {
        VStack(spacing: isCompact ? 14 : 22) {
            VStack(spacing: isCompact ? 6 : 10) {
                AppearanceChoices(
                    title: .boardTheme,
                    selection: theme,
                    showsBoard: true,
                    onOptionSelected: onThemeSelected,
                )
                Text(.hintColorFollowsTheBoardTheme)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            VStack(spacing: isCompact ? 8 : 12) {
                AppearanceChoices(
                    title: .accentColor,
                    selection: accent,
                    showsBoard: false,
                    onOptionSelected: onAccentSelected,
                )
                Button {
                    onAccentSelected(nil)
                } label: {
                    HStack {
                        Text(.matchTheme)
                            .foregroundStyle(.primary)
                        Spacer()
                        Image(systemName: SystemSymbol.checkmark.rawValue)
                            .foregroundStyle(.tint)
                            .opacity(accent == nil ? 1 : 0)
                            .accessibilityHidden(true)
                    }
                    .padding(.horizontal, 16)
                    .frame(minHeight: 48)
                    .background(BoardPalette.panel, in: RoundedRectangle(cornerRadius: 14))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(.accentColor)
                .accessibilityValue(Text(.matchTheme))
                .accessibilityAddTraits(accent == nil ? .isSelected : [])
                .accessibilityIdentifier("accent-automatic")
            }
        }
    }
}
