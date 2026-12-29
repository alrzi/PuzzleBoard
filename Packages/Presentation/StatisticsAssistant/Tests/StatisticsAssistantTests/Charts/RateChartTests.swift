// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import Domain
import Foundation
@testable import ReportCharts
@testable import StatisticsAssistant
import Testing

@Suite("Rates and distributions")
struct RateChartTests {
    @Test
    func `decimal rates use the selected locale`() {
        // Given
        let rate = SampleRate(count: 1, total: 8)

        // When
        let russian = Locale(identifier: "ru_RU")
        let english = Locale(identifier: "en_US")

        // Then
        #expect(rate.percent(in: russian).contains("12,5"))
        #expect(rate.percent(in: english).contains("12.5"))
        #expect(percentagePointChange(0.125, unit: "п. п.", locale: russian).contains("12,5"))
    }

    @Test
    func `the reference uses all decisions weighted by group size`() throws {
        // Given
        let rows = [
            RateGroup(label: "A", rate: SampleRate(count: 1, total: 2)),
            RateGroup(label: "B", rate: SampleRate(count: 1, total: 18)),
        ]

        // When
        let chart = try DeviationChart(
            title: "Errors",
            averageLabel: "Average",
            unit: "pp",
            favorable: .decrease,
            values: rows,
        )
        let json = """
        {"version":1,"root":{"type":"deviationChart","props":{
          "title":"Errors","averageLabel":"Average","unit":"pp","favorable":"decrease",
          "values":[{"label":"A","rate":{"count":1,"total":2}},{"label":"B","rate":{"count":1,"total":18}}]
        }}}
        """
        let decoded = try ComponentCatalog<ReplyComponent>.readOnly().decode(Data(json.utf8))

        // Then
        #expect(chart.average == 0.1)
        guard case let .chart(.deviation(value)) = decoded.root.component else {
            Issue.record("Expected a deviation chart")
            return
        }
        #expect(value.average == 0.1)
    }

    @Test(arguments: TrainingSeries.lengths)
    func `practice recommendations use the selected length and suggested settings`(length: Int) async throws {
        // Given
        let json = """
        {"version":1,"root":{"type":"practiceCard","props":{"title":"T","subtitle":"S","lengthLabel":"L",
        "discipline":"international","theme":"kings","difficulty":"easier","targetLabel":"G",
        "targetPercent":80,"stepsLabel":"Steps","steps":["Check"]}}}
        """

        var catalog = try ReplyCatalog()
        var selected: TrainingSeries?
        catalog.practiceControls = PracticeControls(
            availability: PracticeAvailability(manager: StubTraining(counts: [.kings: 20]), runs: StubTraining()),
        ) { selected = $0 }

        // When
        let reply = try catalog.decode(Data(json.utf8))
        guard case let .chart(.practice(card)) = reply.document.root.component else {
            Issue.record("Expected a practice card")
            return
        }
        let series = try #require(card.exercise.series(length: length))
        let controls = try #require(card.controls)
        let lengths = try await controls.availability.lengths(for: card.exercise)
        controls.onPracticeTapped(series)

        // Then
        #expect(lengths == TrainingSeries.lengths)
        #expect(selected == series)
        #expect(series.discipline == .international)
        #expect(series.themes == [.kings])
        #expect(series.difficulty == .easier)
        #expect(series.length == length)
    }

    @Test(arguments: [
        """
        {"type":"practiceCard","props":{"title":"T","subtitle":"S","lengthLabel":"L","targetLabel":"G",
        "discipline":"russian","theme":"mate","difficulty":"standard",
        "targetPercent":80,"stepsLabel":"Steps","steps":["Check"]}}
        """,
        #"{"type":"outcomeMosaic","props":{"title":"T","values":[{"label":"X","count":0},{"label":"Y","count":0}]}}"#,
        """
        {"type":"pieceProfile","props":{"title":"T","values":[
        {"piece":"king","label":"K","rate":{"count":0,"total":0}}]}}
        """,
        """
        {"type":"comparisonChart","props":{"title":"T","beforeLabel":"A","afterLabel":"B","unit":"pp","values":[
        {"label":"Mate","before":{"count":4,"total":3},"after":{"count":2,"total":3}}]}}
        """,
        """
        {"type":"practiceCard","props":{"title":"T","subtitle":"S","lengthLabel":"L","targetLabel":"G",
        "discipline":"chess","theme":"fork","difficulty":"standard",
        "targetPercent":80,"stepsLabel":"Steps","steps":["   "]}}
        """,
    ])
    func `empty or inconsistent data cannot produce a card`(_ node: String) throws {
        // Given
        let catalog = try ComponentCatalog<ReplyComponent>.readOnly()
        let data = Data(#"{"version":1,"root":\#(node)}"#.utf8)

        // When
        let result = Result { try catalog.decode(data) }

        // Then
        #expect(throws: UIIssue.self) { try result.get() }
    }
}
