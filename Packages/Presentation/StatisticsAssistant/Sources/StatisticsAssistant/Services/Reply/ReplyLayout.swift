// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import Domain
import Foundation
import ReportCharts

/// All sections and tabs share the same limits, in reading order.
struct ReplyLayout {
    private typealias ReportNode = Node<ReplyComponent>

    private var remainingText = StatisticsReportFormat.maximumTextBlocks
    private var remainingStyles = 3
    private var remainingVisuals = StatisticsReportFormat.maximumCharts
    private var remainingItems = 24
    private var usedTabs = false
    private var usedCard = false
    var practiceControls: PracticeControls?
    private(set) var charts: [AnswerChart.Kind] = []

    mutating func compact(_ document: AgentUI.Document<ReplyComponent>) throws -> AgentUI.Document<ReplyComponent> {
        let root: ReportNode
        if case let .capabilities(list) = document.root.component {
            guard !document.root.isTransparent,
                  !list.examples.isEmpty, Set(list.examples.map(\.chart)).count == list.examples.count,
                  list.examples.allSatisfy({ !$0.question.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty })
            else {
                throw StatisticsAgentError.invalidReport
            }
            charts = list.examples.map(\.chart)
            var listNode = document.root
            listNode.modifiers = listNode.modifiers.compactMap { compactStyle($0) }
            root = listNode
        }
        else {
            guard let compacted = item(document.root, depth: 0),
                  conditionCount(compacted) == conditionCount(document.root)
            else {
                throw StatisticsAgentError.invalidReport
            }
            root = compacted
        }
        guard try root.isUsable() else {
            throw StatisticsAgentError.invalidReport
        }
        return AgentUI.Document(root: root, issues: document.issues)
    }

    /// Compaction can remove branches but cannot add conditions. Never leave a switch without its content.
    private func conditionCount(_ node: ReportNode) -> Int {
        guard !node.isTransparent else {
            return 0
        }
        var count = 0
        for case .when in node.modifiers {
            count += 1
        }
        for child in node.slots.values.joined() {
            count += conditionCount(child)
        }
        return count
    }

    private mutating func item(_ node: ReportNode, depth: Int) -> ReportNode? {
        guard depth <= 4, !node.isTransparent else {
            return nil
        }
        let before = self
        guard var result = compactComponent(node, depth: depth) else {
            self = before
            return nil
        }
        result.modifiers = node.modifiers.compactMap { compactStyle($0) }
        return result
    }

    private mutating func compactStyle(_ style: ReplyComponent.Style) -> ReplyComponent.Style? {
        switch style {
        case .when, .tap: return style
        default: break
        }
        guard remainingStyles > 0 else {
            return nil
        }
        remainingStyles -= 1
        switch style {
        case let .padding(padding): return .padding(.init(value: min(padding.value, 12)))
        case let .cornerRadius(radius): return .cornerRadius(.init(value: min(radius.value, 16)))
        default: return style
        }
    }

    private mutating func compactComponent(_ node: ReportNode, depth: Int) -> ReportNode? {
        var result = node
        switch node.component {
        case .column, .row, .grid, .layers:
            guard let children = content(node.content, depth: depth + 1) else {
                return nil
            }
            result.content = children
            switch node.component {
            case let .column(value):
                result.component = .column(Column(spacing: min(value.spacing ?? 12, 16)))

            case let .row(value):
                let gap = min(value.spacing ?? 12, 16)
                result.component = children.count > 2 ? .column(Column(spacing: gap)) : .row(Row(spacing: gap))

            case let .grid(value):
                result.component = .grid(AgentUI.Grid(
                    columns: min(value.columns, 2),
                    spacing: min(value.spacing ?? 12, 16),
                ))

            default:
                break
            }

        case .card where !usedCard:
            usedCard = true
            return card(node, depth: depth + 1)

        case .tabs where !usedTabs:
            usedTabs = true
            return tabs(node, depth: depth + 1)

        case .card, .tabs, .tab, .capabilities:
            return nil

        case let .answer(answer):
            guard let headline = text(answer.headline, limit: 70) else {
                return nil
            }
            let detail = answer.detail.flatMap { text($0, limit: 140) }
            let chart = answer.chart.flatMap { include($0) }
            result.component = .answer(CompactAnswer(headline: headline, detail: detail, chart: chart))

        case .plot, .progress:
            if case .progress = node.component {
                guard remainingItems > 0 else {
                    return nil
                }
                remainingItems -= 1
            }
            guard remainingVisuals > 0 else {
                return nil
            }
            remainingVisuals -= 1

        case let .text(label):
            guard remainingItems > 0, let value = text(label.value, limit: 140) else {
                return nil
            }
            remainingItems -= 1
            result.component = .text(TextComponent(
                value: value,
                size: label.size,
                weight: label.weight,
                color: label.color,
                lines: label.lines,
            ))

        case .button, .symbol, .divider, .shape, .spacer, .time:
            guard remainingItems > 0 else {
                return nil
            }
            remainingItems -= 1

        case let .chart(chart):
            guard let included = include(chart) else {
                return nil
            }
            result.component = .chart(included)
        }
        return result
    }

    private mutating func include(_ chart: AnswerChart) -> AnswerChart? {
        guard remainingVisuals > 0 else {
            return nil
        }
        remainingVisuals -= 1
        charts.append(chart.kind)
        if case var .practice(card) = chart {
            card.controls = practiceControls
            return .practice(card)
        }
        return chart
    }

    private mutating func card(_ node: ReportNode, depth: Int) -> ReportNode? {
        var result = node
        let header = content(node.header ?? [], depth: depth)
        let body = content(node.content, depth: depth)
        let footer = content(node.footer ?? [], depth: depth)
        if let body {
            result.header = header
            result.content = body
            result.footer = footer
            return result
        }
        guard header != nil || footer != nil else {
            return nil
        }
        result.component = .column(Column(spacing: 8))
        result.slots = [:]
        result.content = (header ?? []) + (footer ?? [])
        return result
    }

    private mutating func tabs(_ node: ReportNode, depth: Int) -> ReportNode? {
        var result = node
        var pages: [ReportNode] = []
        for var page in node.content where pages.count < StatisticsReportFormat.maximumTabs {
            guard case let .tab(tab) = page.component else {
                continue
            }
            let title = tab.title.trimmingCharacters(in: .whitespacesAndNewlines)
            if !title.isEmpty, let children = content(page.content, depth: depth) {
                page.component = .tab(ReportTab(title: String(title.prefix(24))))
                page.content = children
                pages.append(page)
            }
        }
        result.content = pages
        return pages.isEmpty ? nil : result
    }

    private mutating func content(_ nodes: [ReportNode], depth: Int) -> [ReportNode]? {
        let items = nodes.compactMap { item($0, depth: depth) }
        return items.isEmpty ? nil : items
    }

    private mutating func text(_ value: String, limit: Int) -> String? {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard remainingText > 0, !trimmed.isEmpty else {
            return nil
        }
        remainingText -= 1
        return trimmed.count <= limit ? trimmed : String(trimmed.prefix(limit - 1)) + "…"
    }
}
