// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import SwiftUI

@ComponentSet
@ComponentKinds
package enum AnalyticsChart: NativeComponentSet, Generable {
    package typealias Style = Modifiers<StatisticsColor>

    case comparison(ComparisonChart)
    case pieces(PieceProfile)
    case mosaic(OutcomeMosaic)
    case deviation(DeviationChart)
    case practice(PracticeCard)
    case heatmap(Heatmap)
    case bars(BarChart)
    case trend(Trend)
    case sparkline(Sparkline)
    case metric(Metric)
    case columns(ColumnChart)
    case line(LineChart)
    case donut(DonutChart)

    package static var valueSchema: GenerationSchema.Value {
        .variants(Dictionary(uniqueKeysWithValues: Kind.allCases.map { ($0.rawValue, $0.component) }))
    }

    package init(_ content: GeneratedContent) throws {
        guard case var .object(properties) = content else {
            throw UIIssue(path: .document, reason: .chartObject)
        }
        guard case let .string(key) = properties.removeValue(forKey: GeneratedContent.Key.kind.rawValue),
              let kind = Kind(rawValue: key)
        else {
            throw UIIssue(path: UIPath(GeneratedContent.Key.kind), reason: .unknownChart)
        }
        try self.init(kind: kind, arguments: .object(properties))
    }
}
