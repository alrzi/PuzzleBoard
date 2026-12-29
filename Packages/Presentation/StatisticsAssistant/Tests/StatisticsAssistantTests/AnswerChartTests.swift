// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import Domain
import Foundation
import ReportCharts
@testable import StatisticsAssistant
import SwiftUI
import Testing

@Suite("Statistics reply formats")
struct AnswerChartTests {
    @Test
    func `the schema and capability list cover every analytics component`() async throws {
        // Given
        let agent = StubStatisticsAgent()
        var conversation = makeConversation(agent: agent)
        let kinds = AnswerChart.Kind.allCases
        let examples = kinds.map { ["chart": $0.rawValue, "question": "Show \($0.rawValue)?"] }
        let data = try JSONSerialization.data(withJSONObject: [
            "version": 1, "root": ["type": "capabilities", "props": ["examples": examples]],
        ])
        let json = try #require(String(data: data, encoding: .utf8))
        await agent.respond(with: json)
        let components = AnswerChart.componentTypes.map { type in type.name }

        // When
        conversation.submit("All formats?")
        let reply = try await conversation.reply(to: "All formats?")
        let format = try #require(await agent.formats.last)
        let document = reply.document
        guard case let .capabilities(list) = document.root.component
        else {
            Issue.record("Expected a capability list")
            return
        }

        // Then
        let names = kinds.map { kind in kind.component.name }
        #expect(Set(components) == Set(names))
        #expect(Set(names).count == kinds.count)
        #expect(Set(format.charts) == Set(kinds.map(\.rawValue)))
        #expect(list.examples.map(\.chart) == kinds)
        for kind in kinds {
            #expect(format.componentGuide.contains(#"{kind:"\#(kind.rawValue)",...\#(kind.component.name).props}"#))
        }
    }

    @Test(arguments: AnswerChart.Kind.allCases)
    func `each format decodes renders at phone width and survives a follow up`(_ kind: AnswerChart.Kind) throws {
        // Given
        let catalog = try ComponentCatalog<ReplyComponent>(
            elements: [CompactAnswer.self],
            modifiers: [],
            actions: [],
            flags: [],
        )
        let data = Data(response(for: kind).utf8)

        // When
        let reply = try catalog.decode(data)
        let decoded = try catalog.decode(data)
        #expect(decoded.id != reply.id)
        guard case let .answer(answer) = decoded.root.component else {
            Issue.record("Missing typed answer")
            return
        }
        let chart = try #require(answer.chart)
        let renderer = ImageRenderer(content: DocumentView(document: decoded, actions: nil))
        renderer.proposedSize = ProposedViewSize(width: 244, height: nil)
        let image = try #require(renderer.cgImage)

        // Then
        #expect(chart.kind == kind)
        #expect(type(of: chart.element) == kind.component)
        #expect(image.width == 244)
        #expect(image.height > 40)
        #expect(decoded.issues.isEmpty)
    }

    @Test
    func `recent formats move behind unused formats but explicit repeats remain available`() async throws {
        // Given
        let agent = StubStatisticsAgent()
        var conversation = makeConversation(agent: agent)

        // When
        for kind in [AnswerChart.Kind.bars, .columns, .bars, .metric] {
            let question = "Show \(kind.rawValue)"
            await agent.respond(with: response(for: kind))
            conversation.submit(question)
            let turn = try #require(conversation.pending.first)
            let reply = try await conversation.reply(to: question)
            conversation.complete(turn.id, with: reply)
        }

        // Then
        let formats = await agent.formats
        try #require(formats.count == 4)
        #expect(formats[1].charts.last == "bars")
        #expect(formats[2].charts.suffix(2) == ["bars", "columns"])
        #expect(formats[3].charts.suffix(2) == ["columns", "bars"])
        #expect(formats.allSatisfy { Set($0.charts) == Set(AnswerChart.Kind.allCases.map(\.rawValue)) })
    }

    @Test
    func `an inline practice card receives the host action after decoding`() throws {
        // Given
        var catalog = try ReplyCatalog()
        var selected: TrainingSeries?
        catalog.practiceControls = PracticeControls(
            availability: PracticeAvailability(manager: StubTraining(counts: [.fork: 10]), runs: StubTraining()),
        ) { selected = $0 }

        // When
        let reply = try catalog.decode(Data(response(for: .practice).utf8))
        guard case let .answer(summary) = reply.document.root.component,
              case let .practice(card) = summary.chart
        else {
            Issue.record("Expected a practice card in the answer")
            return
        }
        let series = try #require(card.exercise.series(length: 10))
        card.controls?.onPracticeTapped(series)

        // Then
        #expect(selected == series)
        #expect(reply.charts == [.practice])
    }

    @Test
    func `every format gets first priority once before the order repeats`() async throws {
        // Given
        let agent = StubStatisticsAgent()
        var conversation = makeConversation(agent: agent)
        _ = try await conversation.reply(to: "Hello")
        let order = try #require(await agent.formats.first?.charts)

        // When
        for name in order {
            let kind = try #require(AnswerChart.Kind(rawValue: name))
            await agent.respond(with: response(for: kind))
            conversation.submit("Show another view")
            let turn = try #require(conversation.pending.first)
            let reply = try await conversation.reply(to: turn.question)
            conversation.complete(turn.id, with: reply)
        }
        _ = try await conversation.reply(to: "What is next?")

        // Then
        let requests = await agent.formats.dropFirst()
        let priorities = requests.dropLast().compactMap(\.charts.first)
        #expect(priorities == order)
        #expect(requests.last?.charts == order)
        #expect(Set(order) == Set(AnswerChart.Kind.allCases.map(\.rawValue)))
    }

    @Test(arguments: [
        #"{"kind":"metric","title":"Count","values":[1,2]}"#,
        #"{"kind":"mosaic","title":"Outcomes","values":[{"label":"a","count":100},{"label":"b","count":21}]}"#,
        #"{"kind":"pieces","title":"Errors","values":[{"piece":"knight","label":"N","rate":{"count":3,"total":2}}]}"#,
        #"{"kind":"heatmap","title":"Hours","rows":[],"columns":[],"minimum":0,"maximum":100}"#,
        #"{"kind":"donut","title":"Results","values":[{"label":"A","value":0},{"label":"B","value":0}]}"#,
    ])
    func `bad formats and contradictory samples fail validation`(_ chart: String) throws {
        // Given
        let catalog = try ComponentCatalog<ReplyComponent>(
            elements: [CompactAnswer.self],
            modifiers: [],
            actions: [],
            flags: [],
        )
        let json = #"{"version":1,"root":{"type":"answer","props":{"headline":"H","chart":\#(chart)}}}"#

        // When
        let result = Result { try catalog.decode(Data(json.utf8)) }

        // Then
        #expect(throws: UIIssue.self) { try result.get() }
    }

    private func response(for kind: AnswerChart.Kind) -> String {
        let fields = switch kind {
        case .columns, .bars, .line, .donut:
            #""values":[{"label":"Mon","value":4},{"label":"Tue","value":3}]"#

        case .trend:
            #""value":-5,"unit":"pp","favorable":"decrease""#

        case .metric:
            #""value":24"#

        case .sparkline:
            #""values":[1,3,5,2]"#

        case .heatmap:
            #""columns":["9","10"],"rows":[{"label":"Mon","values":[0,null]}],"minimum":0,"maximum":100"#

        case .comparison:
            """
            "beforeLabel":"1–7","afterLabel":"8–14","unit":"pp","values":[
              {"label":"Fork","before":{"count":2,"total":5},"after":{"count":4,"total":5}}]
            """

        case .mosaic:
            #""values":[{"label":"Solved","count":12},{"label":"Skipped","count":5}]"#

        case .pieces:
            #""values":[{"piece":"knight","label":"Knight","rate":{"count":2,"total":5}}]"#

        case .deviation:
            """
            "averageLabel":"Mean","unit":"pp","values":[
              {"label":"Fast","rate":{"count":3,"total":10}},{"label":"Slow","rate":{"count":2,"total":20}}]
            """

        case .practice:
            """
            "discipline":"chess","theme":"fork","difficulty":"standard",
            "subtitle":"Chess","lengthLabel":"Puzzles","targetLabel":"Without hints","targetPercent":80,
            "stepsLabel":"How to train","steps":["Look for an exposed king","Check for a fork"]
            """
        }
        return """
        {"version":1,"root":{"type":"answer","props":{"headline":"Example",
          "chart":{"kind":"\(kind.rawValue)","title":"Test",\(fields)}}}}
        """
    }
}
