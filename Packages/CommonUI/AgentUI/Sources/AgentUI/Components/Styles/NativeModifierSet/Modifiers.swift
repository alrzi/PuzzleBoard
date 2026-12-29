// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

@ModifierSet
public nonisolated enum Modifiers<Token: ColorToken>: NativeModifierSet {
    case padding(Padding)
    case background(Background<Token>)
    case cornerRadius(CornerRadius)
    case when(ConditionModifier)
    case tap(TapModifier)
    case frame(FrameModifier)
    case opacity(OpacityModifier)
    case fill(FillModifier<Token>)
}
