// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import Foundation
import SwiftUI
import Testing

@MainActor
@Suite("Tappable document content")
struct TapTests {
    @Test
    func `explicit catalog uses the same action defaults`() throws {
        // Given
        typealias Report = Components<TestColor>
        let catalog = try ComponentCatalog<Report>(
            elements: [ButtonComponent.self, TextComponent<TestColor>.self],
            modifiers: [TapModifier.self, ConditionModifier.self],
            actions: [],
            flags: [],
        )

        // When
        let button = #"{"version":1,"root":{"type":"button","props":{"title":"Open","action":"open"}}}"#

        // Then
        #expect(throws: UIIssue.self) {
            try catalog.decode(Data(button.utf8))
        }
        let json = """
        {"version":1,"root":{"type":"text","props":{"value":"Sample"},"modifiers":[
          {"type":"when","props":{"key":"ready"}},
          {"type":"tap","props":{"action":"open"}}
        ]}}
        """

        // When
        let document = try catalog.decode(Data(json.utf8))

        // Then
        #expect(document.issues.map(\.path.description) == [
            "$.root.modifiers[0].props.key",
            "$.root.modifiers[1].props.action",
        ])
    }

    @Test
    func `transparent button is not interactive`() throws {
        // Given
        let catalog = try ComponentCatalog<Components<TestColor>>.standard(actions: ["drink"], flags: [])
        let json = """
        {"version":1,"root":{"type":"column","slots":{"content":[
          {"type":"text","props":{"value":"Hello"}},
          {"type":"button","props":{"title":"Drink","action":"drink"},
           "modifiers":[{"type":"opacity","props":{"value":0}}]}
        ]}}}
        """

        // When
        let document = try catalog.decode(Data(json.utf8))
        let buttons = RecordedButtons()
        let controls = AgentActions(selected: [], allowed: ["drink"], buttons: buttons)
        let renderer = ImageRenderer(content: DocumentView(document: document, actions: controls))

        // Then
        #expect(document.issues.isEmpty)
        #expect(renderer.cgImage != nil)
        #expect(buttons.names.isEmpty)
    }

    @Test
    func `hidden children do not reserve grid rows or footers`() throws {
        // Given
        let text = #"{"type":"text","props":{"value":"A"}}"#
        let hidden = #"{"type":"text","props":{"value":"B"},"modifiers":[{"type":"when","props":{"key":"ready"}}]}"#
        let catalog = try ComponentCatalog<Components<TestColor>>.standard(actions: [], flags: ["ready"])
        func height(_ root: String) throws -> Int {
            let json = #"{"version":1,"root":\#(root)}"#
            let document = try catalog.decode(Data(json.utf8))
            #expect(document.issues.isEmpty)
            let renderer = ImageRenderer(content: DocumentView(document: document, actions: nil).frame(width: 320))
            return try #require(renderer.cgImage).height
        }

        // When
        let grid = #"{"type":"grid","props":{"columns":2},"slots":{"content":[\#(text),\#(hidden),\#(text)]}}"#
        let card = #"{"type":"card","slots":{"content":[\#(text)],"footer":[\#(hidden)]}}"#

        // Then
        #expect(try height(grid) == height(grid.replacingOccurrences(of: hidden + ",", with: "")))
        #expect(try height(card) == height(card.replacingOccurrences(of: hidden, with: "")))
    }

    @Test(arguments: ["button", "text", "row"])
    func `button insets apply once and respect explicit padding`(kind: String) throws {
        // Given
        let action = #"{"type":"tap","props":{"action":"start"}}"#
        let content = switch kind {
        case "button":
            #""type":"button","props":{"title":"Начать прогулку","action":"start"}"#

        case "text":
            #""type":"text","props":{"value":"Начать прогулку"}"#

        default:
            """
            "type":"row","slots":{"content":[
              {"type":"symbol","props":{"name":"play.fill","size":12}},
              {"type":"text","props":{"value":"Начать прогулку"}}
            ]}
            """
        }
        let controls = AgentActions.local(selected: [], allowed: ["start"]) { _ in }
        let catalog = try ComponentCatalog<Components<TestColor>>.standard(actions: ["start"], flags: [])

        // When
        var widths: [Int] = []
        for padding in [nil, 0, 4] {
            var modifiers = padding.map { [#"{"type":"padding","props":{"value":\#($0)}}"#] } ?? []
            if kind != "button" {
                modifiers.append(action)
            }
            let json = """
            {"version":1,"root":{\(content),"modifiers":[\(modifiers.joined(separator: ","))]}}
            """
            let document = try catalog.decode(Data(json.utf8))
            let renderer = ImageRenderer(content: DocumentView(document: document, actions: controls))
            try widths.append(#require(renderer.cgImage).width)
        }

        // Then
        #expect(widths[0] == widths[1] + 28)
        #expect(widths[2] == widths[1] + 8)
    }

    @Test
    func `the same action can wrap a symbol a gauge text and a card`() throws {
        // Given
        let json = """
        {"version":1,"root":{"type":"column","slots":{"content":[
          {"type":"symbol","props":{"name":"drop.fill"},"modifiers":[{"type":"tap","props":{"action":"drink"}}]},
          {"type":"progress","props":{"value":250,"total":2000,"style":"ring"},
           "modifiers":[{"type":"tap","props":{"action":"drink","label":"Добавить стакан"}}]},
          {"type":"text","props":{"value":"Ещё"},"modifiers":[{"type":"tap","props":{"action":"drink"}}]},
          {"type":"card","slots":{"content":[{"type":"text","props":{"value":"+250 мл"}}]},
           "modifiers":[{"type":"tap","props":{"action":"drink"}}]}
        ]}}}
        """
        let catalog = try ComponentCatalog<Components<TestColor>>.standard(actions: ["drink"], flags: [])
        let buttons = RecordedButtons()
        let controls = AgentActions(selected: [], allowed: ["drink"], buttons: buttons)

        // When
        let document = try catalog.decode(Data(json.utf8))
        let image = ImageRenderer(content: DocumentView(document: document, actions: controls))
        image.proposedSize = ProposedViewSize(width: 280, height: nil)

        // Then
        #expect(document.issues.isEmpty)
        #expect(image.cgImage != nil)
        #expect(buttons.names.count >= 4)
        #expect(Set(buttons.names) == ["drink"])
    }

    @Test
    func `siblings accept separate actions`() throws {
        // Given
        let json = """
        {"version":1,"root":{"type":"row","slots":{"content":[
          {"type":"button","props":{"title":"+","action":"drink"}},
          {"type":"text","props":{"value":"Drink"},"modifiers":[{"type":"tap","props":{"action":"drink"}}]}
        ]}}}
        """

        // When
        let catalog = try ComponentCatalog<Components<TestColor>>.standard(actions: ["drink"], flags: [])

        // Then
        #expect(try catalog.decode(Data(json.utf8)).issues.isEmpty)
    }

    @Test
    func `discarded container cannot block parent action`() throws {
        // Given
        let json = """
        {"version":1,"root":{"type":"column","slots":{"content":[
          {"type":"card","slots":{"content":[{"type":"button","props":{"title":"X","action":"open"}}],
            "footer":false}},
          {"type":"text","props":{"value":"Open"}}
        ]},"modifiers":[{"type":"tap","props":{"action":"open"}}]}}
        """
        let catalog = try ComponentCatalog<Components<TestColor>>.standard(actions: ["open"], flags: [])

        // When
        let document = try catalog.decode(Data(json.utf8))

        // Then
        #expect(document.issues.map(\.path.description) == ["$.root.slots.content[0].slots.footer"])
        guard case .column = document.root.component, case let .tap(tap) = document.root.modifiers.last else {
            Issue.record("Missing action on the surviving content")
            return
        }
        #expect(tap.action == "open")
        #expect(document.root.content.count == 1)
    }

    @Test(arguments: [true, false], [
        #"{"type":"when","props":{"key":"ready"}}"#,
        #"{"type":"opacity","props":{"value":0}}"#,
    ])
    func `hidden action does not create button`(tapFirst: Bool, condition: String) throws {
        // Given
        let tap = #"{"type":"tap","props":{"action":"drink"}}"#
        let modifiers = tapFirst ? [tap, condition] : [condition, tap]
        let json = """
        {"version":1,"root":{"type":"column","slots":{"content":[
          {"type":"text","props":{"value":"Hello"}},
          {"type":"text","props":{"value":"More"},"modifiers":[\(modifiers.joined(separator: ","))]}
        ]}}}
        """
        let catalog = try ComponentCatalog<Components<TestColor>>.standard(actions: ["drink"], flags: ["ready"])
        let document = try catalog.decode(Data(json.utf8))
        let buttons = RecordedButtons()
        let controls = AgentActions(selected: [], allowed: ["drink"], buttons: buttons)

        // When
        let renderer = ImageRenderer(content: DocumentView(document: document, actions: controls))

        // Then
        #expect(document.issues.isEmpty)
        #expect(renderer.cgImage != nil)
        #expect(buttons.names.isEmpty)
    }

    @Test(arguments: [
        #"{"type":"button","props":{"title":"+","action":"drink"}}"#,
        #"{"type":"text","props":{"value":"+"},"modifiers":[{"type":"tap","props":{"action":"drink"}}]}"#,
        """
        {"type":"card","slots":{"header":[{"type":"button","props":{"title":"+","action":"drink"}}],
         "content":[{"type":"text","props":{"value":"Header button"}}]}}
        """,
    ])
    func `a tap cannot contain another control`(child: String) throws {
        // Given
        let json = """
        {"version":1,"root":{"type":"row","slots":{"content":[\(child)]},
          "modifiers":[{"type":"tap","props":{"action":"drink"}}]}}
        """

        let catalog = try ComponentCatalog<Components<TestColor>>.standard(actions: ["drink"], flags: [])

        // When
        let result = try catalog.decode(Data(json.utf8))

        // Then
        #expect(result.issues.count == 1)
        #expect(result.issues.first?.path.description.hasPrefix("$.root.modifiers") == true)
    }

    @Test(arguments: [
        #"{"type":"tap","props":{"action":"other"}}"#,
        #"{"type":"tap","props":{"action":"drink","label":" "}}"#,
        #"{"type":"tap","props":{"action":"drink"}},{"type":"tap","props":{"action":"drink"}}"#,
    ])
    func `only one valid tap may be attached`(modifiers: String) throws {
        // Given
        let json = """
        {"version":1,"root":{"type":"text","props":{"value":"Drink"},"modifiers":[\(modifiers)]}}
        """

        let catalog = try ComponentCatalog<Components<TestColor>>.standard(actions: ["drink"], flags: [])

        // When
        let result = try catalog.decode(Data(json.utf8))

        // Then
        #expect(result.issues.count == 1)
        #expect(result.issues.first?.path.description.hasPrefix("$.root.modifiers") == true)
    }
}
