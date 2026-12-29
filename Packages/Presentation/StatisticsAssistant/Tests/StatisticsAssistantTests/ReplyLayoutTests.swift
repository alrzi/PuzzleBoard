// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import Domain
import Foundation
import ReportCharts
@testable import StatisticsAssistant
import SwiftUI
import Testing

@Suite("Composed chat reports")
struct ReplyLayoutTests {
    @Test
    func `invisible children cannot use the text budget or reappear after compaction`() throws {
        // Given
        let json = """
        {"version":1,"root":{"type":"column","slots":{"content":[
          {"type":"text","props":{"value":"Title"},"modifiers":[
            {"type":"padding","props":{"value":1}},{"type":"padding","props":{"value":2}},
            {"type":"padding","props":{"value":3}}]},
          {"type":"text","props":{"value":"Hidden"},"modifiers":[
            {"type":"opacity","props":{"value":0}},{"type":"tap","props":{"action":"details"}}]},
          {"type":"text","props":{"value":"Summary"}}
        ]}}}
        """

        // When
        let reply = try ReplyCatalog().decode(Data(json.utf8))
        let labels = reply.document.root.content.compactMap { node -> String? in
            guard case let .text(text) = node.component else {
                return nil
            }
            return text.value
        }

        // Then
        #expect(labels == ["Title", "Summary"])
    }

    @Test
    func `compaction cannot remove the target of A period switch`() throws {
        // Given
        let json = """
        {"version":1,"root":{"type":"column","slots":{"content":[
          {"type":"button","props":{"title":"Month","action":"period.month"}},
          {"type":"metric","props":{"title":"First","value":1}},
          {"type":"metric","props":{"title":"Second","value":2}},
          {"type":"metric","props":{"title":"Month","value":3},
           "modifiers":[{"type":"when","props":{"key":"period.month"}}]}
        ]}}}
        """

        // When
        let catalog = try ReplyCatalog()

        // Then
        #expect(throws: StatisticsAgentError.invalidReport) {
            try catalog.decode(Data(json.utf8))
        }
    }

    @Test(arguments: [
        #"{"type":"spacer"}"#,
        #"{"type":"divider"}"#,
        #"{"type":"button","props":{"title":"Month","action":"period.month"},"modifiers":[{"type":"when","props":{"key":"period.week"}}]}"#,
        #"{"type":"text","props":{"value":"Hidden"},"modifiers":[{"type":"when","props":{"key":"details"}}]}"#,
        #"{"type":"capabilities","props":{"examples":[{"chart":"metric","question":"A"},{"chart":"metric","question":"B"}]}}"#,
    ])
    func `rejects invisible or ambiguous reports`(root: String) throws {
        // Given
        let catalog = try ReplyCatalog()

        // When
        let json = #"{"version":1,"root":\#(root)}"#

        // Then
        #expect(throws: StatisticsAgentError.self) {
            try catalog.decode(Data(json.utf8))
        }
    }

    @Test
    func `discarded containers do not consume layout limits`() throws {
        // Given
        let json = """
        {"version":1,"root":{"type":"column","slots":{"content":[
          {"type":"card","slots":{"content":[{"type":"text","props":{"value":" "}}]}},
          {"type":"tabs","slots":{"content":[
            {"type":"tab","props":{"title":" "},"slots":{"content":[{"type":"text","props":{"value":"Skip"}}]}}
          ]}},
          {"type":"card","slots":{"content":[{"type":"tabs","slots":{"content":[
            {"type":"tab","props":{"title":"Day"},"slots":{"content":[{"type":"text","props":{"value":"Kept"}}]}}
          ]}}]}}
        ]}}}
        """

        // When
        let reply = try ReplyCatalog().decode(Data(json.utf8))
        let children = reply.document.root.content

        // Then
        #expect(children.count == 1)
        guard case .card = children.first?.component, case .tabs = children.first?.content.first?.component else {
            Issue.record("Expected the second card and tabs to survive")
            return
        }
    }

    @Test
    func `rejected progress does not hide the summary`() throws {
        // Given
        let gauge = #"{"type":"progress","props":{"value":1,"total":2}}"#
        let items = Array(repeating: gauge, count: 25).joined(separator: ",")
        let json = """
        {"version":1,"root":{"type":"column","slots":{"content":[
          \(items),{"type":"text","props":{"value":"Summary"}}
        ]}}}
        """

        // When
        let reply = try ReplyCatalog().decode(Data(json.utf8))

        // Then
        #expect(reply.document.root.content.count == StatisticsReportFormat.maximumCharts + 1)
    }

    @Test
    func `the agent receives a smaller catalog than the validation schema`() async throws {
        // Given
        let agent = StubStatisticsAgent()
        let chat = makeConversation(agent: agent)
        let reports = try ReplyCatalog().reports
        let original = try reports.jsonSchema().count

        // When
        _ = try await chat.reply(to: "Hello")
        let format = try #require(await agent.formats.last)
        let size = format.componentGuide.utf8.count

        // Then
        Attachment.record(format.componentGuide, named: "AgentUI-catalog.txt")
        #expect(size < original / 3)
        #expect(reports.guide.joined(separator: "\n") == format.componentGuide)
        #expect(format.componentGuide.contains("modifier tap "))
        #expect(format.componentGuide.contains("period.week"))
    }

    @Test
    func `chat preserves tap after the style budget but rejects a widget action`() async throws {
        // Given
        let agent = StubStatisticsAgent()
        let chat = makeConversation(agent: agent)
        let json = """
        {"version":1,"root":{"type":"text","props":{"value":"Details"},"modifiers":[
          {"type":"padding","props":{"value":4}},{"type":"fill","props":{"color":"teal"}},
          {"type":"cornerRadius","props":{"value":6}},{"type":"tap","props":{"action":"details"}}
        ]}}
        """
        await agent.respond(with: json)

        // When
        let reply = try await chat.reply(to: "Show details")

        // Then
        #expect(reply.answer.contains(#""type":"tap""#))
        #expect(reply.answer.contains(#""action":"details""#))
        await agent.respond(with: json.replacingOccurrences(of: "details", with: "drink"))
        await #expect(throws: StatisticsAgentError.invalidReport) {
            try await chat.reply(to: "Report")
        }
    }

    @Test
    func `chat buttons select content only in the current answer`() async throws {
        // Given
        let agent = StubStatisticsAgent()
        let chat = makeConversation(agent: agent)
        await agent.respond(with: """
        {"version":1,"root":{"type":"column","slots":{"content":[
          {"type":"button","props":{"title":"More","action":"details"}},
          {"type":"text","props":{"value":"Week"},"modifiers":[{"type":"when","props":{"key":"details"}}]}
        ]}}}
        """)
        let first = ChatActionHandler()
        let second = ChatActionHandler()

        // When
        let reply = try await chat.reply(to: "Compare")
        first.perform("details")
        first.perform("period.day")
        first.perform("drink")

        // Then
        let document = reply.document
        let expanded = ImageRenderer(content: DocumentView(document: document, actions: first.controls))
        let collapsed = ImageRenderer(content: DocumentView(document: document, actions: second.controls))
        expanded.proposedSize = ProposedViewSize(width: 280, height: nil)
        collapsed.proposedSize = ProposedViewSize(width: 280, height: nil)
        let open = try #require(expanded.cgImage)
        let closed = try #require(collapsed.cgImage)
        #expect(closed.height > 0)
        #expect(open.height > closed.height)
        #expect(reply.answer.contains("when"))
        #expect(reply.answer.contains("button"))
        #expect(first.selected == ["details", "period.day"])
        #expect(second.selected == ["period.week"])
        #expect(await agent.formats.first?.componentGuide.contains("period.day") == true)
    }

    @Test(arguments: [
        ("Report", """
        {"version":1,"root":{"type":"column","slots":{"content":[
          {"type":"text","props":{"value":"Water"}},
          {"type":"button","props":{"title":"+","action":"drink"}}
        ]}}}
        """),
        ("How many?", """
        {"version":1,"root":{"type":"column","slots":{"content":[
          {"type":"text","props":{"value":"  "}},
          {"type":"capabilities","props":{"examples":[{"chart":"metric","question":"How many?"}]}}
        ]}}}
        """),
    ])
    func `a report cannot embed a widget action or nested capabilities`(
        question: String,
        response: String,
    ) async {
        // Given
        let agent = StubStatisticsAgent()
        let chat = makeConversation(agent: agent)
        await agent.respond(with: response)

        // When the model claims a personal result without reading statistics
        // Then the report is rejected
        await #expect(throws: StatisticsAgentError.invalidReport) {
            try await chat.reply(to: question)
        }
    }

    @Test
    func `the agent receives the layouts chart types and modifiers available to the chat`() async throws {
        // Given
        let agent = StubStatisticsAgent()
        let chat = makeConversation(agent: agent)

        // When
        _ = try await chat.reply(to: "Compare my weeks")
        let format = try #require(await agent.formats.first)
        let schema = format.componentGuide

        // Then
        let common = Components<StatisticsColor>.componentTypes + AnalyticsChart.componentTypes
        for type in common + ReplyComponent.componentTypes {
            #expect(schema.contains("component \(type.name) "))
        }
        for type in ReplyComponent.Style.modifierTypes {
            #expect(schema.contains("modifier \(type.name) "))
        }
    }

    @Test
    func `a registered overlay preserves its alignment and the report limits`() async throws {
        // Given
        let agent = StubStatisticsAgent()
        let chat = makeConversation(agent: agent)
        await agent.respond(with: """
        {"version":1,"root":{"type":"layers","props":{"alignment":"topLeading"},"slots":{"content":[
          {"type":"text","props":{"value":"First"}},
          {"type":"text","props":{"value":"Second"}},
          {"type":"text","props":{"value":"Third"}}
        ]}}}
        """)

        // When
        let reply = try await chat.reply(to: "Compare")

        // Then
        let document = reply.document
        guard case let .layers(layers) = document.root.component
        else {
            Issue.record("Expected a layered container")
            return
        }
        #expect(layers.alignment == .topLeading)
        #expect(document.root.content.count == StatisticsReportFormat.maximumTextBlocks)
        #expect(reply.answer.contains("Third"))
    }

    @Test(arguments: [244, 314])
    func `a card with tabs and a styled metric fits a phone and counts hidden charts`(width: Int) async throws {
        // Given
        let agent = StubStatisticsAgent()
        var chat = makeConversation(agent: agent)
        await agent.respond(with: """
        {"version":1,"root":{"type":"card","slots":{
          "header":[{"type":"text","props":{"value":"Итоги недели"}}],
          "content":[{"type":"tabs","slots":{"content":[
            {"type":"tab","props":{"title":"Итог"},"slots":{"content":[
              {"type":"metric","props":{"title":"Задачи","value":20},
               "modifiers":[{"type":"background","props":{"color":"teal"}}]}
            ]}},
            {"type":"tab","props":{"title":"По дням"},"slots":{"content":[
              {"type":"lineChart","props":{"title":"Решено","values":[{"label":"Пн","value":4},{"label":"Вт","value":5}]}}
            ]}}
          ]}}],
          "footer":[{"type":"text","props":{"value":"За семь дней"}}]
        }}}
        """)
        chat.submit("Итоги недели")
        let message = try #require(chat.pending.first)

        // When
        let reply = try await chat.reply(to: message.question)
        let document = reply.document
        let renderer = ImageRenderer(content: DocumentView(document: document, actions: nil))
        renderer.proposedSize = ProposedViewSize(width: CGFloat(width), height: nil)
        let image = try #require(renderer.cgImage)
        chat.complete(message.id, with: reply)
        _ = try await chat.reply(to: "А на прошлой неделе?")

        // Then
        #expect(image.width == width)
        #expect(image.height > 100)
        #expect(reply.charts == [.metric, .line])
        #expect(reply.answer.contains("background"))
        #expect(reply.answer.contains("За семь дней"))
        #expect(await agent.contexts.last?.first?.answer == reply.answer)
        #expect(await agent.formats.last?.charts.suffix(2) == ["metric", "line"])
    }

    @Test
    func `one limit covers inline charts and every branch and keeps source JSON in history`() async throws {
        // Given
        let agent = StubStatisticsAgent()
        let chat = makeConversation(agent: agent)
        await agent.respond(with: """
        {"version":1,"root":{"type":"column","slots":{"content":[
          {"type":"answer","props":{"headline":"Results","chart":{"kind":"metric","title":"First","value":1}}},
          {"type":"row","slots":{"content":[
            {"type":"metric","props":{"title":"Second","value":2}},
            {"type":"metric","props":{"title":"Third","value":3}}
          ]}},
          {"type":"tabs","slots":{"content":[
            {"type":"tab","props":{"title":"Overflow"},"slots":{"content":[
              {"type":"metric","props":{"title":"Fourth","value":4}}
            ]}}
          ]}}
        ]}}}
        """)

        // When
        let reply = try await chat.reply(to: "How am I doing?")

        // Then
        #expect(reply.charts == [.metric, .metric])
        #expect(reply.answer.contains("Second"))
        #expect(reply.answer.contains("Third"))
        #expect(reply.answer.contains("Fourth"))
        #expect(reply.answer.contains("Overflow"))
        #expect(reply.answer.contains("tabs"))
    }

    @Test
    func `keep just two short explanations and two tabs even when the chart budget is not exhausted`() async throws {
        // Given
        let agent = StubStatisticsAgent()
        let chat = makeConversation(agent: agent)
        let longText = String(repeating: "А", count: 300)
        await agent.respond(with: """
        {"version":1,"root":{"type":"tabs","slots":{"content":[
          {"type":"tab","props":{"title":"Now"},"slots":{"content":[
            {"type":"text","props":{"value":"\(longText)"}},
            {"type":"text","props":{"value":"Second"}},
            {"type":"text","props":{"value":"Extra paragraph"}}
          ]}},
          {"type":"tab","props":{"title":"Before"},"slots":{"content":[
            {"type":"metric","props":{"title":"Yesterday","value":5}}
          ]}},
          {"type":"tab","props":{"title":"Extra tab"},"slots":{"content":[
            {"type":"metric","props":{"title":"Last week","value":20}}
          ]}}
        ]}}}
        """)

        // When
        let reply = try await chat.reply(to: "Compare")

        // Then
        let document = reply.document
        guard case .tabs = document.root.component,
              case let .text(first) = document.root.content.first?.content.first?.component
        else {
            Issue.record("Missing tabs or introductory text")
            return
        }
        let pages = document.root.content
        #expect(pages.compactMap { ($0.component.element as? ReportTab)?.title } == ["Now", "Before"])
        #expect(pages.first?.content.count == 2)
        #expect(first.value.count == 140)
        #expect(first.value.hasSuffix("…"))
        #expect(reply.charts == [.metric])
        #expect(reply.answer.contains("Extra"))
    }

    @Test
    func `a two metric grid keeps both results on a narrow phone`() async throws {
        // Given
        let agent = StubStatisticsAgent()
        let chat = makeConversation(agent: agent)
        await agent.respond(with: """
        {"version":1,"root":{"type":"grid","props":{"columns":5},"slots":{"content":[
          {"type":"metric","props":{"title":"Без подсказок","value":15}},
          {"type":"metric","props":{"title":"С подсказкой","value":5}}
        ]}}}
        """)

        // When
        let reply = try await chat.reply(to: "Подсказки")
        let document = reply.document
        let renderer = ImageRenderer(content: DocumentView(document: document, actions: nil))
        renderer.proposedSize = ProposedViewSize(width: 244, height: nil)
        let image = try #require(renderer.cgImage)

        // Then
        guard case let .grid(grid) = document.root.component else {
            Issue.record("Missing grid")
            return
        }
        #expect(image.width == 244)
        #expect(grid.columns == 2)
        #expect(document.root.content.count == 2)
    }
}

extension ReplyLayoutTests {
    private nonisolated static let spacers = Array(repeating: #"{"type":"spacer"}"#, count: 23).joined(separator: ",")

    @Test(arguments: [
        """
        {"version":1,"root":{"type":"column","slots":{"content":[
          {"type":"text","props":{"value":"Week"}},\(ReplyLayoutTests.spacers),
          {"type":"button","props":{"title":"Month","action":"period.month"}},
          {"type":"metric","props":{"title":"Month","value":3},"modifiers":[{"type":"when","props":{"key":"period.month"}}]}
        ]}}}
        """,
        """
        {"version":1,"root":{"type":"capabilities","props":{"examples":[{"chart":"metric","question":"How?"}]},"modifiers":[
          {"type":"padding","props":{"value":1}},{"type":"padding","props":{"value":2}},
          {"type":"padding","props":{"value":3}},{"type":"opacity","props":{"value":0}}
        ]}}
        """,
        """
        {"version":1,"root":{"type":"shape","props":{"kind":"circle"},
          "modifiers":[{"type":"tap","props":{"action":"details","label":"More"}}]}}
        """,
        """
        {"version":1,"root":{"type":"capabilities","props":{"examples":[{"chart":"metric","question":"How?"}]},
        "modifiers":[{"type":"when","props":{"key":"period.week"}},{"type":"tap","props":{"action":"period.month"}}]}}
        """,
        """
        {"version":1,"root":{"type":"tabs","slots":{"content":[
          {"type":"tab","props":{"title":"First"},"slots":{"content":[{"type":"spacer"}]}},
          {"type":"tab","props":{"title":"Next"},"slots":{"content":[{"type":"text","props":{"value":"Next"}}]}}
        ]}}}
        """,
    ])
    func `rejects layouts that hide content or leave actions without targets`(json: String) throws {
        // Given
        let catalog = try ReplyCatalog()

        // When
        let data = Data(json.utf8)

        // Then
        #expect(throws: StatisticsAgentError.invalidReport) {
            try catalog.decode(data)
        }
    }

    @Test
    func `tappable shape can reveal details`() throws {
        // Given
        let json = """
        {"version":1,"root":{"type":"column","slots":{"content":[
          {"type":"shape","props":{"kind":"circle"},"modifiers":[{"type":"tap","props":{"action":"details","label":"More"}}]},
          {"type":"text","props":{"value":"More"},"modifiers":[{"type":"when","props":{"key":"details"}}]}
        ]}}}
        """

        // When
        let catalog = try ReplyCatalog()

        // Then decoding succeeds without throwing
        _ = try catalog.decode(Data(json.utf8))
    }
}
