// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

#if DEBUG
    import AsyncExtensions

    final class PreviewAppearance: BoardAppearanceManaging {
        private let appearance = CurrentValueAsyncSequence(
            BoardAppearance(theme: .forest, accentOverride: nil, playerPieceSet: .classic),
        )

        var appearanceSequence: CurrentValueAsyncSequenceReadOnly<BoardAppearance> {
            appearance.readOnly()
        }

        var lastSelectedAppearance: BoardAppearance {
            get async { await appearance.value }
        }

        func set(_ selection: BoardAppearanceSelection) async {
            await appearance.withValue { value in
                switch selection {
                case let .theme(theme): value = value.with(theme: theme)
                case let .accent(accent): value = value.with(accentOverride: accent)
                case let .pieces(pieces): value = value.with(playerPieceSet: pieces)
                }
            }
        }
    }
#endif
