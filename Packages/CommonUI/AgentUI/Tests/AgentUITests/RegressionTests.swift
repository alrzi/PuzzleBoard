// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import Foundation
import SwiftUI
import Testing

@ComponentSet
private enum Controls: NativeComponentSet {
    typealias Style = Modifiers<TestColor>

    case probe(GridProbe)
    case control(OptionalControl)
    case column(Column)
    case grid(AgentUI.Grid)
    case text(TextComponent<TestColor>)
}

@ComponentSet
private enum InvalidLeaves: NativeComponentSet {
    typealias Style = Modifiers<TestColor>

    @IncludeLeaves case included(Controls)
}

private enum ValueFailure: Error {
    case invalid
}

private struct CustomValue: Generable {
    static let valueSchema = GenerationSchema.Value.string

    init(_ content: GeneratedContent) throws(ValueFailure) {
        guard content == .string("ok") else {
            throw ValueFailure.invalid
        }
    }
}

@Component(name: "control", description: "Optional action")
private struct OptionalControl: NativeUIComponent {
    @Guide(.action)
    let trigger: String?
    let values: [CustomValue]?

    var body: some View {
        Text("Control")
    }
}

@Test
func `included containers are rejected`() throws {
    // Given
    let leaves: [any UIElement.Type] = [TextComponent<TestColor>.self]

    // When
    let catalog = try ComponentCatalog<InvalidLeaves>(elements: leaves, modifiers: [], actions: [], flags: [])

    // Then
    #expect(!catalog.guide.isEmpty)
    #expect(throws: UIIssue.self) { try ComponentCatalog<InvalidLeaves>.readOnly() }
}

@Test(arguments: [false, true])
func `optional action blocks tap only when bound`(bound: Bool) throws {
    // Given
    let catalog = try ComponentCatalog<Controls>.standard(actions: ["open"], flags: [])
    let props = bound ? #"{"trigger":"open"}"# : "{}"
    let json = """
    {"version":1,"root":{"type":"control","props":\(props),
     "modifiers":[{"type":"tap","props":{"action":"open"}}]}}
    """

    // When
    let document = try catalog.decode(Data(json.utf8))

    // Then
    #expect(document.root.modifiers.count == (bound ? 0 : 1))
    #expect(document.issues.map(\.path.description) == (bound ? ["$.root.modifiers[0]"] : []))
}

@Test
func `custom error keeps property and index`() throws {
    // Given
    let catalog = try ComponentCatalog<Controls>.readOnly()
    let json = #"{"version":1,"root":{"type":"control","props":{"values":["ok","bad"]}}}"#

    // When
    do {
        _ = try catalog.decode(Data(json.utf8))
        Issue.record("Expected a custom error")
    }
    catch let issue as UIIssue {
        // Then
        #expect(issue.underlyingError as? ValueFailure == .invalid)
        #expect(issue.path.description == "$.root.props.values[1]")
    }
}

@Test
func `rejected siblings are reported once`() throws {
    // Given
    let catalog = try ComponentCatalog<Controls>.readOnly()
    let json = """
    {"version":1,"root":{"type":"column","slots":{"content":[
      {"type":"text","props":{"value":"OK"}},
      {"type":"column","slots":{"content":[{"type":"a"},{"type":"b"}]}}
    ]}}}
    """

    // When
    let document = try catalog.decode(Data(json.utf8))

    // Then
    #expect(document.root.content.count == 1)
    #expect(document.issues.map(\.path.description) == [
        "$.root.slots.content[1].slots.content[0].type",
        "$.root.slots.content[1].slots.content[1].type",
    ])
}

@Component(name: "probe", description: "Stateful cell")
private struct GridProbe: NativeUIComponent {
    var body: some View {
        ProbeCell()
    }

    @MainActor
    func render(actions: AgentActions?) -> some View {
        ProbeCell(visible: actions?.isSelected("show") == true)
    }
}

@MainActor
private final class CellLog: ObservableObject {
    var identities: [Bool: UUID] = [:]
}

private struct ProbeCell: View {
    @EnvironmentObject private var log: CellLog
    @State private var identity = UUID()
    var visible = false

    var body: some View {
        log.identities[visible] = identity
        return Text("Cell")
    }
}

#if canImport(UIKit)
    import UIKit

    @Test
    @MainActor
    func `grid cell keeps state when changing rows`() throws {
        // Given
        let catalog = try ComponentCatalog<Controls>.standard(actions: [], flags: ["show"])
        let json = """
        {"version":1,"root":{"type":"grid","props":{"columns":2},"slots":{"content":[
          {"type":"text","props":{"value":"A"},"modifiers":[{"type":"when","props":{"key":"show"}}]},
          {"type":"text","props":{"value":"B"}},{"type":"probe"}
        ]}}}
        """
        let document = try catalog.decode(Data(json.utf8))
        let log = CellLog()
        func content(_ visible: Bool) -> some View {
            let actions = AgentActions.local(selected: visible ? ["show"] : [], allowed: []) { _ in }
            return DocumentView(document: document, actions: actions).environmentObject(log)
        }
        let host = UIHostingController(rootView: content(true))
        let size = CGSize(width: 360, height: 400)
        host.view.frame = CGRect(origin: .zero, size: size)
        _ = host.sizeThatFits(in: size)
        host.view.setNeedsLayout()
        host.view.layoutIfNeeded()
        let before = try #require(log.identities[true])

        // When
        host.rootView = content(false)
        _ = host.sizeThatFits(in: size)
        host.view.setNeedsLayout()
        host.view.layoutIfNeeded()

        // Then
        #expect(log.identities[false] == before)
    }
#endif
