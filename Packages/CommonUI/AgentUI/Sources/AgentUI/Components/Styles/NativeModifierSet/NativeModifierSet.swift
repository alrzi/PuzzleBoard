// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

public protocol NativeModifierSet: Sendable, ViewModifier {
    nonisolated var modifier: (any UIModifier)? { get }
    nonisolated static var modifierTypes: [any UIModifier.Type] { get }

    nonisolated static func resolve(_ modifier: any UIModifier) -> Self?
}
