// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

@ComponentSet
public enum Components<Token: ColorToken>: NativeComponentSet {
    public typealias Style = Modifiers<Token>

    case column(Column)
    case row(Row)
    case grid(AgentUI.Grid)
    case layers(Layers)
    case card(Card)
    case tabs(Tabs)
    case tab(ReportTab)
    case button(ButtonComponent)
    case text(TextComponent<Token>)
    case time(TimeComponent)
    case symbol(SymbolComponent<Token>)
    case shape(ShapeComponent<Token>)
    case progress(GaugeComponent<Token>)
    case spacer(SpacerComponent)
    case divider(DividerComponent<Token>)
}
