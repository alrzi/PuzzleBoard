// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import Domain
import Foundation
import ReportCharts

struct StatisticsReply {
    let answer: String
    let document: AgentUI.Document<ReplyComponent>
    let charts: [AnswerChart.Kind]

    init(document: AgentUI.Document<ReplyComponent>, source: String, controls: PracticeControls?) throws {
        var layout = ReplyLayout()
        layout.practiceControls = controls
        self.document = try layout.compact(document)
        answer = source
        charts = layout.charts
    }
}
