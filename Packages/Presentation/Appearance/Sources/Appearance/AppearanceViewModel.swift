// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Observation

@Observable
public final class AppearanceViewModel: Identifiable {
    private let manager: any BoardAppearanceManaging
    private let writer: AppearanceSelectionWriter

    private(set) var appearance: BoardAppearance?

    init(manager: any BoardAppearanceManaging, writer: AppearanceSelectionWriter) {
        self.manager = manager
        self.writer = writer
    }

    func screenLoadTaskStarted() async {
        for await selection in manager.appearanceSequence {
            guard !Task.isCancelled else {
                return
            }
            appearance = selection
        }
    }

    func themeSelected(_ theme: BoardTheme) {
        writer.submit(.theme(theme))
    }

    func accentSelected(_ accent: BoardTheme?) {
        writer.submit(.accent(accent))
    }

    func pieceSetSelected(_ pieces: PlayerPieceSet) {
        writer.submit(.pieces(pieces))
    }
}
