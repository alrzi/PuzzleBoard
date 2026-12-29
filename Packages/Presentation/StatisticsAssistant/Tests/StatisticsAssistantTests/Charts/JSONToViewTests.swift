// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import CoreGraphics
import Foundation
import ReportCharts
@testable import StatisticsAssistant
import SwiftUI
import Testing

@MainActor
@Suite("From JSON to SwiftUI")
struct JSONToViewTests {
    @Test
    func `a JSON column renders both metrics in the order they arrived`() throws {
        // Given
        // 1. В ответе одна колонка. Внутри slots.content лежат две метрики.
        let json = """
        {
          "version": 1,
          "root": {
            "type": "column",
            "slots": {
              "content": [
                { "type": "metric", "props": { "title": "Решено задач", "value": 20 } },
                { "type": "metric", "props": { "title": "Ошибок", "value": 5 } }
              ]
            }
          }
        }
        """
        Attachment.record(json, named: "01-response.json")

        let catalog = try ComponentCatalog<ReplyComponent>(
            elements: [Column.self, Metric.self],
            modifiers: [],
            actions: [],
            flags: [],
        )

        // When
        let data = Data(json.utf8)
        let document: AgentUI.Document<ReplyComponent> = try catalog.decode(data)

        // Then
        #expect(document.issues.isEmpty)

        // 4. У корневой колонки извлекаем массив дочерних узлов [Node<ReplyComponent>].
        let root = document.root
        let nodes = root.content
        guard case let .column(column) = root.component else {
            Issue.record("Expected a column at the root")
            return
        }
        #expect(column.spacing == nil)
        try #require(nodes.count == 2)

        // 5. Каждый узел уже содержит готовую структуру Metric.
        guard case let .chart(.metric(solved)) = nodes[0].component,
              case let .chart(.metric(errors)) = nodes[1].component
        else {
            Issue.record("Expected two metric nodes")
            return
        }
        #expect(solved.title == "Решено задач")
        #expect(solved.value == 20)
        #expect(errors.title == "Ошибок")
        #expect(errors.value == 5)

        let tree = """
        root = .column
        ├── nodes[0] = .metric  \(solved.title) — \(solved.value.formatted())
        └── nodes[1] = .metric  \(errors.title) — \(errors.value.formatted())
        """
        Attachment.record(tree, named: "02-nodes.txt")

        // When
        // 6. AgentUIView получает весь документ. NodeView обходит узлы колонки по порядку.
        let view = DocumentView(document: document, actions: nil)
        let image = try render(view)
        Attachment.record(image, named: "03-view.png", as: .png)

        // Then
        // 7. Сравниваем результат с теми же метриками, размещёнными вручную в SwiftUI.
        let expected = VStack(alignment: .leading, spacing: 16) {
            solved.body
            errors.body
        }
        let reference = try render(expected)
        #expect(image.width == reference.width)
        #expect(image.height == reference.height)
        let pixels = try #require(image.dataProvider?.data)
        let expectedPixels = try #require(reference.dataProvider?.data)
        #expect(CFEqual(pixels, expectedPixels))
    }

    private func render(_ view: some View) throws -> CGImage {
        let renderer = ImageRenderer(content: view.padding(20).frame(width: 320).background(.background))
        renderer.scale = 2
        return try #require(renderer.cgImage)
    }
}
