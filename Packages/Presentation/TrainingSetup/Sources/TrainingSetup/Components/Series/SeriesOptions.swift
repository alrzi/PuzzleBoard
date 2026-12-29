// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import Domain
import SwiftUI

struct SeriesOptions: View {
    @Environment(\.dynamicTypeSize)
    private var typeSize

    @Environment(\.verticalSizeClass)
    private var verticalSizeClass

    let draft: SeriesDraft
    let inventory: TrainingInventory
    let onDifficultySelected: @MainActor (TrainingDifficulty) -> Void
    let onLengthSelected: @MainActor (Int) -> Void

    var body: some View {
        let lengths = draft.availableLengths(in: inventory)
        let stacked = typeSize >= .xxLarge || verticalSizeClass == .compact
        let layout = stacked ? AnyLayout(VStackLayout(spacing: 8)) : AnyLayout(HStackLayout(spacing: 8))
        layout {
            Menu {
                Picker(.setupLength, selection: Binding(get: { draft.length }, set: onLengthSelected)) {
                    ForEach(TrainingSeries.lengths, id: \.self) { length in
                        Text(.inventoryCount(length))
                            .tag(length)
                            .disabled(!lengths.contains(length))
                    }
                }
                .pickerStyle(.inline)
            } label: {
                OptionLabel(title: .inventoryCount(draft.length))
            }
            .accessibilityLabel(Text(.setupLength))
            .accessibilityValue(Text(.inventoryCount(draft.length)))
            .accessibilityIdentifier("setup-length")
            Menu {
                Picker(.setupLevel, selection: Binding(get: { draft.difficulty }, set: onDifficultySelected)) {
                    ForEach(TrainingDifficulty.allCases, id: \.self) { level in
                        Text(level.trainingTitle).tag(level)
                    }
                }
                .pickerStyle(.inline)
            } label: {
                OptionLabel(title: draft.difficulty.trainingTitle)
            }
            .accessibilityLabel(Text(.setupLevel))
            .accessibilityValue(Text(draft.difficulty.trainingTitle))
            .accessibilityIdentifier("setup-difficulty")
        }
        .buttonStyle(.glass)
        .buttonBorderShape(.capsule)
        .tint(.primary)
    }
}

private struct OptionLabel: View {
    let title: LocalizedStringResource

    var body: some View {
        HStack(spacing: 6) {
            Text(title)
            Image(systemName: SystemSymbol.chevronDown.rawValue)
                .font(.caption.bold())
                .accessibilityHidden(true)
        }
        .font(.subheadline.weight(.semibold))
        .frame(maxWidth: .infinity, minHeight: 32)
        .contentShape(.rect)
    }
}
