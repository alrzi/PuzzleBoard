// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public protocol BoardAppearanceManaging {
    associatedtype AppearanceObservation: AsyncSequence<BoardAppearance, Never>

    var appearanceSequence: AppearanceObservation { get }
    var lastSelectedAppearance: BoardAppearance { get async }

    func set(_ selection: BoardAppearanceSelection) async
}
