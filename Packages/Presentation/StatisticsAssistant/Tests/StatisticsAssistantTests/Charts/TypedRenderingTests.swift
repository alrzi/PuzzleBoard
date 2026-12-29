// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import Foundation
import ReportCharts
@testable import StatisticsAssistant
import SwiftUI
import Testing

@MainActor
@Suite("Typed rendering")
struct TypedRenderingTests {
    @Test
    func `a registered native component survives nested layouts and repeated styles in order`() throws {
        // Given
        let catalog = try ComponentCatalog<TestComponents>.readOnly()
        let json = """
        {"version":1,"root":{"type":"column","props":{"spacing":0},"slots":{"content":[
          {"type":"stripe","props":{"height":11},"modifiers":[
            {"type":"padding","props":{"value":5}},{"type":"exactHeight","props":{"value":30}},
            {"type":"padding","props":{"value":3}}]},
          {"type":"stripe","props":{"height":13}}
        ]}}}
        """

        // When
        let document = try catalog.decode(Data(json.utf8))
        let decoded = try catalog.decode(Data(json.utf8))
        let renderer = ImageRenderer(content: DocumentView(document: decoded, actions: nil))
        renderer.proposedSize = ProposedViewSize(width: 180, height: nil)
        let image = try #require(renderer.cgImage)

        // Then
        #expect(decoded.issues.isEmpty)
        #expect(image.height == 30 + 6 + 13)
        for tree in [document, decoded] {
            guard case let .column(column) = tree.root.component,
                  let child = tree.root.content.first, case let .stripe(stripe) = child.component,
                  child.modifiers.count == 3,
                  case let .padding(inner) = child.modifiers[0],
                  case let .exactHeight(height) = child.modifiers[1],
                  case let .padding(outer) = child.modifiers[2]
            else {
                Issue.record("Expected a typed stripe with all three modifiers")
                return
            }
            #expect(column.spacing == 0)
            #expect([inner.value, height.value, outer.value] == [5, 30, 3])
            #expect(stripe.height == 11)
        }
    }

    @Test(arguments: [32, 33])
    func `modifier budget`(_ count: Int) throws {
        // Given
        let modifier = #"{"type":"padding","props":{"value":1}}"#
        let list = Array(repeating: modifier, count: count).joined(separator: ",")
        let json = """
        {"version":1,"root":{"type":"stripe","props":{"height":10},"modifiers":[\(list)]}}
        """

        // When
        let document = try ComponentCatalog<TestComponents>.readOnly().decode(Data(json.utf8))
        let image = try #require(ImageRenderer(content: DocumentView(document: document, actions: nil)).cgImage)

        // Then
        #expect(image.height == (count == 32 ? 74 : 10))
        #expect(document.issues.count == (count == 32 ? 0 : 1))
    }

    @Test
    func `reopening uses the selected component set`() throws {
        // Given
        let data = Data(#"{"version":1,"root":{"type":"stripe","props":{"height":10}}}"#.utf8)

        // When the component set is incomplete
        // Then catalog creation fails
        #expect(throws: UIIssue.self) {
            try ComponentCatalog<ReplyComponent>(elements: [Stripe.self], modifiers: [], actions: [], flags: [])
        }

        // When
        let full = try ComponentCatalog<TestComponents>.readOnly().decode(data)

        // Then
        #expect(full.issues.isEmpty)
        guard case .stripe = full.root.component else {
            Issue.record("Expected stripe")
            return
        }
    }

    @Test
    func `unsupported modifier keeps content`() throws {
        // Given
        let elements: [any UIElement.Type] = [TextComponent<StatisticsColor>.self]

        // When the component set is incomplete
        // Then catalog creation fails
        #expect(throws: UIIssue.self) {
            try ComponentCatalog<ReplyComponent>(
                elements: elements,
                modifiers: [ExactHeight.self],
                actions: [],
                flags: [],
            )
        }

        // When
        let catalog = try ComponentCatalog<ReplyComponent>(elements: elements, modifiers: [], actions: [], flags: [])
        let json = """
        {"version":1,"root":{"type":"text","props":{"value":"Visible"},
          "modifiers":[{"type":"exactHeight","props":{"value":28}}]}}
        """
        let document = try catalog.decode(Data(json.utf8))

        // Then
        #expect(document.issues.map(\.path.description) == ["$.root.modifiers[0].type"])
        #expect(ImageRenderer(content: DocumentView(document: document, actions: nil)).cgImage != nil)
    }
}

@ComponentSet
private enum TestComponents: NativeComponentSet {
    typealias Style = TestStyles

    case column(Column)
    case stripe(Stripe)
}

@ModifierSet
private nonisolated enum TestStyles: NativeModifierSet {
    case padding(Padding)
    case exactHeight(ExactHeight)
}

@Component(name: "stripe", description: "Single stripe")
private struct Stripe: NativeUIComponent {
    let height: Double

    var body: some View {
        Color.teal.frame(width: 30, height: height)
    }
}

@Component(name: "exactHeight", description: "Constrain the height")
private nonisolated struct ExactHeight: UIModifier {
    let value: Double

    @MainActor
    func body(content: Content) -> some View {
        content.frame(height: value)
    }
}
