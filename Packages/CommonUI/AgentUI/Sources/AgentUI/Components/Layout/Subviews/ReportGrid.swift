// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

struct ReportGrid<Components: NativeComponentSet>: View {
    @Environment(\.dynamicTypeSize)
    private var dynamicTypeSize
    let columns: Int
    let spacing: Double
    let nodes: [Node<Components>]
    let actions: AgentActions?

    var body: some View {
        ReportGridLayout(columns: dynamicTypeSize.isAccessibilitySize ? 1 : columns, spacing: spacing) {
            ForEach(nodes.indices, id: \.self) { index in
                if nodes[index].isVisible(in: actions) {
                    NodeView(node: nodes[index], actions: actions)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }
}

/// Keep cells under one parent so reflow does not reset their SwiftUI state.
private struct ReportGridLayout: Layout {
    let columns: Int
    let spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) -> CGSize {
        arrange(subviews, width: proposal.width, origin: nil)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) {
        _ = arrange(subviews, width: bounds.width, origin: bounds.origin)
    }

    private func arrange(_ cells: Subviews, width: CGFloat?, origin: CGPoint?) -> CGSize {
        guard !cells.isEmpty else {
            return .zero
        }
        let count = min(columns, cells.count)
        let gaps = spacing * CGFloat(count - 1)
        let available: CGFloat
        if let width, width.isFinite {
            available = max(0, width)
        }
        else {
            let ideal = cells.reduce(CGFloat.zero) { max($0, $1.sizeThatFits(.unspecified).width) }
            available = max(count > 1 ? 100 : 0, ideal) * CGFloat(count) + gaps
        }
        let across = available >= CGFloat(count) * 100 + gaps ? count : 1
        let cellWidth = (available - spacing * CGFloat(across - 1)) / CGFloat(across)
        let proposal = ProposedViewSize(width: cellWidth, height: nil)
        var top: CGFloat = 0
        var height: CGFloat = 0
        for index in cells.indices {
            let column = index % across
            if column == 0, index > 0 {
                top += height + spacing
                height = 0
            }
            let cell = cells[index]
            height = max(height, cell.sizeThatFits(proposal).height)
            if let origin {
                let point = CGPoint(x: origin.x + CGFloat(column) * (cellWidth + spacing), y: origin.y + top)
                cell.place(at: point, anchor: .topLeading, proposal: proposal)
            }
        }
        return CGSize(width: available, height: top + height)
    }
}
