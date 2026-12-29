// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain

final class AppearanceSelectionWriter {
    private let manager: any BoardAppearanceManaging
    private var pendingWrite: Task<Void, Never>?

    init(manager: any BoardAppearanceManaging) {
        self.manager = manager
    }

    func submit(_ selection: BoardAppearanceSelection) {
        // Preserve tap order even when the settings sheet closes and reopens.
        let previous = pendingWrite
        pendingWrite = Task { [manager] in
            await previous?.value
            await manager.set(selection)
        }
    }
}
