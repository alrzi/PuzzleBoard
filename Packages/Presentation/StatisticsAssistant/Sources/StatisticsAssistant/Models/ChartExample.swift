// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import Foundation
import ReportCharts

@Schema
nonisolated struct ChartExample: Generable {
    let chart: AnswerChart.Kind
    let question: String

    var title: LocalizedStringResource {
        switch chart {
        case .comparison: .comparisonChartTitle
        case .pieces: .piecesChartTitle
        case .mosaic: .mosaicChartTitle
        case .deviation: .deviationChartTitle
        case .practice: .practiceChartTitle
        case .heatmap: .heatmapChartTitle
        case .bars: .barsChartTitle
        case .trend: .trendChartTitle
        case .sparkline: .sparklineChartTitle
        case .metric: .metricChartTitle
        case .columns: .columnChartTitle
        case .line: .lineChartTitle
        case .donut: .donutChartTitle
        }
    }

    var symbol: String {
        switch chart {
        case .comparison: "arrow.left.arrow.right"
        case .pieces: "square.grid.3x2"
        case .mosaic: "square.grid.3x3.fill"
        case .deviation: "plusminus"
        case .practice: "checklist"
        case .heatmap: "square.grid.3x3"
        case .bars: "chart.bar.xaxis"
        case .trend: "arrow.up.right"
        case .sparkline: "waveform.path.ecg"
        case .metric: "number"
        case .columns: "chart.bar.fill"
        case .line: "chart.xyaxis.line"
        case .donut: "chart.pie.fill"
        }
    }
}
