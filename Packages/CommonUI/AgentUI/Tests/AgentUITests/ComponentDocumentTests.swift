// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import Foundation
import SwiftUI
import Testing

@Suite("Composing components")
struct ComponentDocumentTests {
    @Test
    func `nested bindings cannot bypass host restrictions`() {
        // Given
        let actions = Set(["open"])

        // When nested bindings exceed host permissions
        // Then catalog creation fails
        #expect(throws: UIIssue.self) {
            try ComponentCatalog<NestedControls>.standard(actions: actions, flags: [])
        }
    }

    @Test(arguments: ["   ", String(repeating: "🇷🇺", count: 25)])
    func `rejected only child keeps its exact path`(title: String) throws {
        // Given
        let catalog = try ComponentCatalog<Components<TestColor>>.standard(actions: ["open"], flags: [])
        let json = """
        {"version":1,"root":{"type":"column","slots":{"content":[
          {"type":"button","props":{"title":"\(title)","action":"open"}}
        ]}}}
        """

        // When
        do {
            _ = try catalog.decode(Data(json.utf8))
            Issue.record("Invalid button was accepted")
        }
        catch let issue as UIIssue {
            // Then
            let content = UIPath.root[.slots].appending(Column.Field.content)
            let expected = content[0][.props].appending(ButtonComponent.Field.title)
            #expect(issue.path == expected)
            #expect(issue.path.description == "$.root.slots.content[0].props.title")
        }
    }

    @Test
    func `missing null and unknown fields are distinct`() throws {
        // Given
        let catalog = try ComponentCatalog<Components<TestColor>>.readOnly()
        let json = """
        {"version":1,"root":{"type":"column","slots":{"content":[
          {"type":"text","props":{}},
          {"type":"text","props":{"value":"A","lines":null}},
          {"type":"text","props":{"value":"B","other":1}},
          {"type":"text","props":{"value":"C","lines":"2"}},
          {"type":"text","props":{"value":"D"}}
        ]}}}
        """

        // When
        let document = try catalog.decode(Data(json.utf8))

        // Then
        #expect(document.root.content.count == 1)
        #expect(document.issues.map(\.path.description) == [
            "$.root.slots.content[0].props.value",
            "$.root.slots.content[1].props.lines",
            "$.root.slots.content[2].props.other",
            "$.root.slots.content[3].props.lines",
        ])
    }

    @Test
    func `host palette defines colors for components and modifiers`() throws {
        // Given
        let catalog = try ComponentCatalog<Components<TestColor>>.readOnly()
        let json = """
        {"version":1,"root":{"type":"text","props":{"value":"Title","color":"brand"},
          "modifiers":[{"type":"background","props":{"color":"brand"}},{"type":"fill","props":{"color":"brand"}}]}}
        """

        // When
        let document = try catalog.decode(Data(json.utf8))

        // Then
        #expect(document.issues.isEmpty)
        guard case let .text(text) = document.root.component,
              case let .background(background) = document.root.modifiers.first,
              case let .fill(fill) = document.root.modifiers.last
        else {
            Issue.record("Expected the host color in all three positions")
            return
        }
        #expect(text.color == .brand)
        #expect(background.color == .brand)
        #expect(fill.color.color == .purple)

        // When
        let schema = try #require(String(data: catalog.jsonSchema(), encoding: .utf8))

        // Then
        #expect(schema.contains(#""brand""#))
        #expect(!schema.contains(#""blue""#))
        #expect(throws: UIIssue.self) {
            try catalog.decode(Data(json.replacingOccurrences(of: "brand", with: "blue").utf8))
        }
    }

    @Test
    @MainActor
    func `a new control declares its action on any property and supplies its own label`() throws {
        // Given
        let catalog = try ComponentCatalog<TestControls>.standard(
            actions: ["mark"],
            flags: ["ready"],
        )
        let json = """
        {"version":1,"root":{"type":"bookmark","props":{"trigger":"mark"},
          "modifiers":[{"type":"when","props":{"key":"ready"}}]}}
        """
        let actions = AgentActions.local(selected: ["ready"], allowed: ["mark"]) { _ in }

        // When
        let document = try catalog.decode(Data(json.utf8))
        let image = ImageRenderer(content: DocumentView(document: document, actions: actions))
        let schema = try #require(String(data: catalog.jsonSchema(), encoding: .utf8))

        // Then
        #expect(document.issues.isEmpty)
        #expect(image.cgImage?.width == 80)
        #expect(schema.contains(#""component-bookmark""#))
        #expect(!schema.contains(#""component-column""#))
        #expect(!schema.contains(#""component-text""#))
        #expect(throws: UIIssue.self) {
            try catalog.decode(Data(json.replacingOccurrences(of: "\"mark\"", with: "\"ready\"").utf8))
        }
        let nested = json.replacingOccurrences(
            of: #""when","props":{"key":"ready"}"#,
            with: #""tap","props":{"action":"mark"}"#,
        )
        #expect(try catalog.decode(Data(nested.utf8)).issues.map(\.path.description) == ["$.root.modifiers[0]"])
        #expect(actions.button(for: "ready") { Text("Blocked") } == nil)
    }

    @Test
    func `the component catalog supplies wiring roles and time constraints to the model`() throws {
        // Given
        let catalog = try ComponentCatalog<Components<TestColor>>.readOnly()

        // When
        let entries = catalog.guide

        // Then
        #expect(entries.contains { $0.hasPrefix("modifier tap ") && $0.contains("@action") })
        #expect(entries.contains { $0.hasPrefix("component button ") && $0.contains("@action") })
        #expect(entries.contains { $0.hasPrefix("modifier when ") && $0.contains("@flag") })
        #expect(entries.contains { $0.hasPrefix("component time ") && $0.contains("seconds only for countdown") })
    }

    @Test(arguments: [0, 33])
    func `a host allowlist cannot weaken a component's own constraints`(length: Int) throws {
        // Given
        let name = String(repeating: "x", count: length)
        let json = #"{"version":1,"root":{"type":"button","props":{"title":"+","action":"\#(name)"}}}"#
        let catalog = try ComponentCatalog<Components<TestColor>>.standard(actions: [name], flags: [])

        // When the component set is incomplete
        // Then catalog creation fails
        #expect(throws: UIIssue.self) {
            try catalog.decode(Data(json.utf8))
        }
    }

    @Test
    func `catalog contains only universal types`() throws {
        // Given
        let catalog = try ComponentCatalog<Components<TestColor>>.readOnly()

        // When
        let schema = try #require(String(data: catalog.jsonSchema(), encoding: .utf8))

        // Then
        for type in Components<TestColor>.componentTypes {
            #expect(schema.contains("component-" + type.name))
        }
        #expect(schema.contains("component-tabs"))
        #expect(!schema.contains("component-metric"))
        #expect(!schema.contains("component-plot"))
    }

    @Test
    func `layers keep signed values and labels`() throws {
        // Given
        let json = """
        {"version":1,"root":{"type":"layers","slots":{"content":[
          {"type":"progress","props":{"value":-5,"total":10,"style":"ring"}},
          {"type":"text","props":{"value":"Balance"}}
        ]}}}
        """

        // When
        let document = try ComponentCatalog<Components<TestColor>>.readOnly().decode(Data(json.utf8))

        // Then
        guard case .layers = document.root.component,
              case let .progress(gauge) = document.root.content.first?.component,
              case let .text(label) = document.root.content.last?.component
        else {
            Issue.record("Expected progress behind a caption")
            return
        }
        #expect(gauge.value == -5)
        #expect(label.value == "Balance")
        #expect(document.issues.isEmpty)
    }

    @Test
    func `time preserves milliseconds`() throws {
        // Given
        let json = """
        {"version":1,"root":{"type":"time","props":{"startMs":1700000000125,"seconds":1,"style":"countdown"}}}
        """

        // When
        let document = try ComponentCatalog<Components<TestColor>>.readOnly().decode(Data(json.utf8))

        // Then
        guard case let .time(value) = document.root.component else {
            Issue.record("Missing countdown")
            return
        }
        #expect(value.seconds == 1)
        #expect(value.startMs == 1_700_000_000_125)
    }

    @Test
    func `nesting limit includes root`() throws {
        // Given
        let catalog = try ComponentCatalog<Components<TestColor>>.readOnly()
        var node = #"{"type":"text","props":{"value":"Leaf"}}"#
        for _ in 1..<32 {
            node = #"{"type":"column","slots":{"content":[\#(node)]}}"#
        }

        // When
        let valid = Data(#"{"version":1,"root":\#(node)}"#.utf8)
        let deeper = Data(#"{"version":1,"root":{"type":"row","slots":{"content":[\#(node)]}}}"#.utf8)

        // Then
        #expect(try catalog.decode(valid).issues.isEmpty)
        #expect(throws: UIIssue.self) { try catalog.decode(deeper) }
    }

    @Test
    func `limits are per document`() throws {
        // Given
        let catalog = try ComponentCatalog<Components<TestColor>>.readOnly()
        let leaf = #"{"type":"text","props":{"value":"OK"}}"#
        let nodes = Array(repeating: leaf, count: 512).joined(separator: ",")
        let json = #"{"version":1,"root":{"type":"column","slots":{"content":[\#(nodes)]}}}"#

        // When
        let result = try catalog.decode(Data(json.utf8))

        // Then
        #expect(result.issues.map(\.path.description) == ["$.root.slots.content[511]"])
        #expect(throws: UIIssue.self) { try catalog.decode(Data(repeating: 32, count: 1_048_577)) }
        let valid = #"{"version":1,"root":\#(leaf)}"#
        #expect(try catalog.decode(Data(valid.utf8)).issues.isEmpty)
    }

    @Test(arguments: [
        #"{"type":"column","slots":{"content":[]}}"#,
        #"{"type":"tabs","slots":{"content":[{"type":"text","props":{"value":"X"}}]}}"#,
        #"{"type":"plot"}"#,
        #"{"type":"metric"}"#,
        #"{"type":"text","props":{"value":{"$value":"counter"}}}"#,
    ])
    func `invalid roots are rejected`(_ node: String) throws {
        // Given
        let catalog = try ComponentCatalog<Components<TestColor>>.readOnly()

        // When
        let data = Data(#"{"version":1,"root":\#(node)}"#.utf8)

        // Then
        #expect(throws: UIIssue.self) { try catalog.decode(data) }
    }
}

@ComponentSet
private enum TestControls: NativeComponentSet {
    typealias Style = Modifiers<TestColor>

    case bookmark(Bookmark)
}

@Component(name: "bookmark", description: "Save the current item")
private struct Bookmark: NativeUIComponent {
    @AgentUI.Guide(.action, .maxCount(12))
    let trigger: String

    var body: some View {
        Label("Save", systemImage: "bookmark")
    }

    @MainActor
    func render(actions: AgentActions?) -> some View {
        actions?.button(for: trigger) { body }
            .buttonStyle(.plain)
            .frame(width: 80, height: 44)
    }
}

@Schema
private struct NestedAction: Generable {
    @Guide(.action)
    let name: String
}

@Component(name: "nested", description: "Test nested actions")
private struct NestedControl: NativeUIComponent {
    let items: [NestedAction]

    var body: some View {
        EmptyView()
    }
}

@ComponentSet
private enum NestedControls: NativeComponentSet {
    typealias Style = Modifiers<TestColor>

    case nested(NestedControl)
}

@Schema
private struct ObservedValue: Generable {
    var count: Int = 0 {
        didSet {}
    }

    var doubled: Int {
        count * 2
    }
}

@Test
func `schema includes stored observers and skips computed properties`() throws {
    // Given
    let input = GeneratedContent.object(["count": .integer(7)])

    // When
    let value = try ObservedValue(input)

    // Then
    #expect(value.doubled == 14)
    #expect(throws: UIIssue.self) {
        try ObservedValue(.object(["count": .integer(7), "doubled": .integer(14)]))
    }
}

@Component(name: "computedSlot", description: "Generic container")
private struct ComputedSlot<Value> {
    let label: String

    @Slot static var content: GenerationSchema.Slot {
        .init(minimum: 1, maximum: nil, allowsModifiers: true, children: nil)
    }
}

@Test
func `computed slots are registered`() {
    // Given
    typealias Slot = ComputedSlot<Int>

    // When
    let minimum = Slot.slotSchemas["content"]?.minimum

    // Then
    #expect(minimum == 1)
    #expect(ComputedSlot<Int>.propertySchemas.keys.sorted() == ["label"])
}

@Test
func `nested schema errors use generated fields and array indices`() throws {
    // Given
    let content = GeneratedContent.array([.object(["count": .string("wrong")])])

    // When
    do {
        _ = try [ObservedValue](content)
        Issue.record("Expected an integer error")
    }
    catch let issue as UIIssue {
        // Then
        #expect(issue.path.description == "[0].count")
        #expect(UIPath(ObservedValue.Field.count).description == "count")
    }
}

@Test
func `unknown key is one segment even when it contains dots`() throws {
    // Given
    let catalog = try ComponentCatalog<Components<TestColor>>.readOnly()
    let json = #"{"version":1,"root":{"type":"text","props":{"value":"OK","a.b":1}}}"#

    // When
    do {
        _ = try catalog.decode(Data(json.utf8))
        Issue.record("Expected an unknown property")
    }
    catch let issue as UIIssue {
        // Then
        enum Key: String {
            case dotted = "a.b"
            case a
            case b
        }

        let props = UIPath.root[.props]
        #expect(issue.path == props.appending(Key.dotted))
        #expect(issue.path != props.appending(Key.a).appending(Key.b))
    }
}
