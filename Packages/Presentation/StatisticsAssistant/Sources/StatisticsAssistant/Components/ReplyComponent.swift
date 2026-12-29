// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import ReportCharts
import SwiftUI

@ComponentSet
nonisolated enum ReplyComponent: NativeComponentSet {
    typealias Style = Modifiers<StatisticsColor>

    case column(Column)
    case row(Row)
    case grid(AgentUI.Grid)
    case layers(Layers)
    case card(Card)
    case tabs(Tabs)
    case tab(ReportTab)
    case button(ButtonComponent)
    case text(TextComponent<StatisticsColor>)
    case time(TimeComponent)
    case symbol(SymbolComponent<StatisticsColor>)
    case shape(ShapeComponent<StatisticsColor>)
    case progress(GaugeComponent<StatisticsColor>)
    case spacer(SpacerComponent)
    case divider(DividerComponent<StatisticsColor>)
    @IncludeLeaves case chart(AnswerChart)
    case plot(PlotComponent)
    case answer(CompactAnswer)
    case capabilities(CapabilityList)
}
