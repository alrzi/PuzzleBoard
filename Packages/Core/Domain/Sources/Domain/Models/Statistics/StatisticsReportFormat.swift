// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public struct StatisticsReportFormat: Sendable {
    public static let maximumCharts = 2
    public static let maximumTabs = 2
    public static let maximumTextBlocks = 2

    public let componentGuide: String
    public let charts: [String]

    public init(componentGuide: String, charts: [String]) {
        self.componentGuide = componentGuide
        self.charts = charts
    }
}
