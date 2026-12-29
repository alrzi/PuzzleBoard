// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import Foundation
import ReportCharts
@testable import StatisticsAssistant
import Testing

@Suite("Agent contract")
struct CatalogTests {
    @Test
    func `required slots must have A finite document`() throws {
        // Given
        let containers: [any UIElement.Type] = [Column.self, Row.self, Card.self, Tabs.self, ReportTab.self]

        // When the component set is incomplete
        // Then catalog creation fails
        #expect(throws: UIIssue.self) {
            try ComponentCatalog<ReplyComponent>(elements: containers, modifiers: [], actions: [], flags: [])
        }

        // When
        let catalog = try ComponentCatalog<ReplyComponent>(
            elements: containers + [Metric.self],
            modifiers: [],
            actions: [],
            flags: [],
        )
        let json = """
        {"version":1,"root":{"type":"tabs","slots":{"content":[
          {"type":"tab","props":{"title":"Today"},"slots":{"content":[
            {"type":"metric","props":{"title":"Solved","value":7}}
          ]}}
        ]}}}
        """

        // Then
        #expect(try catalog.decode(Data(json.utf8)).issues.isEmpty)
    }

    @Test
    func `the standard schema includes every layout chart and modifier`() throws {
        // Given
        let components = ReplyComponent.componentTypes
        let modifiers = ReplyComponent.Style.modifierTypes

        // When
        let schema = try ComponentCatalog<ReplyComponent>.readOnly().jsonSchema()
        let json = try #require(String(data: schema, encoding: .utf8))

        // Then
        for type in components {
            #expect(json.contains(#""component-\#(type.name)":"#))
        }
        for type in modifiers {
            #expect(json.contains(#""type":{"const":"\#(type.name)"}"#))
        }
    }

    @Test
    func `only registered component types are advertised with their nested constraints`() throws {
        // Given
        let catalog = try ComponentCatalog<ReplyComponent>(
            elements: [BarChart.self, TextComponent<StatisticsColor>.self],
            modifiers: [],
            actions: [],
            flags: [],
        )

        // When
        let schema = try catalog.jsonSchema()
        let root = try #require(JSONSerialization.jsonObject(with: schema) as? [String: Any])
        let definitions = try #require(root["$defs"] as? [String: Any])
        let json = try #require(String(data: schema, encoding: .utf8))

        // Then
        #expect(Set(definitions.keys) == ["node", "component-barChart", "component-text"])
        #expect(json.contains(#""minItems":1"#))
        #expect(json.contains(#""maxItems":24"#))
        #expect(json.contains(#""required":["label","value"]"#))
        #expect(json.contains(BarChart.usage))
    }

    @Test
    func `guide and schema restrict tabs to registered pages`() throws {
        // Given
        let catalog = try ComponentCatalog<ReplyComponent>.readOnly()

        // When
        let tabs = try #require(catalog.guide.first { $0.hasPrefix("component tabs ") })
        let schema = try #require(String(data: catalog.jsonSchema(), encoding: .utf8))

        // Then
        #expect(tabs.contains("content:[tab] count=1.. unstyled"))
        #expect(schema.contains(##""content":{"items":{"allOf":[{"oneOf":[{"$ref":"#/$defs/component-tab"}]}"##))
    }

    @Test
    func `catalogs isolate action names`() throws {
        // Given
        let catalog = try ComponentCatalog<Components<StatisticsColor>>.standard(actions: ["details"], flags: ["ready"])

        // When
        let other = try ComponentCatalog<Components<StatisticsColor>>.standard(actions: ["drink"], flags: ["ready"])

        // Then
        #expect(catalog.guide.contains { $0.hasPrefix("modifier tap ") && $0.contains("details") })
        #expect(!catalog.guide.contains { $0.contains("drink") })
        #expect(other.guide.contains { $0.hasPrefix("component button ") && $0.contains("drink") })
    }

    @Test
    func `duplicate identifiers are rejected when constructing a catalog`() {
        // Given
        let duplicate = TextComponent<StatisticsColor>.self

        // When
        let result = Result {
            try ComponentCatalog<ReplyComponent>(
                elements: ReplyComponent.componentTypes + [duplicate],
                modifiers: [],
                actions: [],
                flags: [],
            )
        }

        // Then
        #expect(throws: UIIssue.self) { try result.get() }
    }

    @Test
    func `a catalog cannot advertise tabs without registering the allowed page type`() {
        // Given
        let pageContainer = Tabs.self

        // When
        let result = Result {
            try ComponentCatalog<ReplyComponent>(
                elements: [pageContainer],
                modifiers: [],
                actions: [],
                flags: [],
            )
        }

        // Then
        #expect(throws: UIIssue.self) { try result.get() }
    }
}
