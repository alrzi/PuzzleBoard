// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import Domain
import ReportCharts
import SwiftUI

struct StatisticsReportView: View {
    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    @Environment(\.dynamicTypeSize)
    private var typeSize

    @State private var position = ScrollPosition(edge: .bottom)

    let model: StatisticsReportModel
    let onPracticeTapped: (TrainingSeries) -> Void

    var body: some View {
        let activeID = model.activeID
        let animation = reduceMotion ? Animation.easeOut(duration: 0.15) : .smooth(duration: 0.32).delay(0.06)
        let transition = reduceMotion ? AnyTransition.opacity : .opacity.combined(with: .offset(y: 6))
        let loadingTransition = AnyTransition.opacity.animation(.easeOut(duration: 0.12))
        ScrollView {
            LazyVStack(spacing: 20) {
                ForEach(model.messages) { message in
                    let active = message.id == activeID
                    VStack(alignment: .leading, spacing: 12) {
                        QuestionBubble(text: message.question)
                        ZStack(alignment: .topLeading) {
                            if let reply = message.reply {
                                ReplyBubble(document: reply, actions: message.actions.controls)
                                    .textSelection(.enabled)
                                    .padding(.trailing, typeSize.isAccessibilitySize ? 0 : 12)
                                    .transition(transition)
                                    .zIndex(1)
                            }
                            else if active {
                                StatisticsLoading().transition(loadingTransition)
                            }
                        }
                        .animation(animation, value: active)
                    }
                }
            }
        }
        .contentMargins(.horizontal, typeSize.isAccessibilitySize ? 8 : 16, for: .scrollContent)
        .contentMargins(.vertical, 12, for: .scrollContent)
        .scrollPosition($position)
        .scrollDismissesKeyboard(.interactively)
        .defaultScrollAnchor(.bottom, for: .sizeChanges)
        .onChange(of: model.selectedSeries) { _, series in
            if let series {
                model.selectedSeries = nil
                onPracticeTapped(series)
            }
        }
        .onChange(of: model.messages.count) { previous, current in
            if current > previous {
                position.scrollTo(edge: .bottom)
            }
        }
    }
}

private struct ReplyBubble: View {
    let document: AgentUI.Document<ReplyComponent>
    let actions: AgentActions

    var body: some View {
        if case .card = document.root.component {
            DocumentView(document: document, actions: actions)
        }
        else {
            DocumentView(document: document, actions: actions)
                .padding(16)
                .background(.background, in: .rect(cornerRadius: 20))
        }
    }
}

private struct QuestionBubble: View {
    let text: String

    var body: some View {
        Text(verbatim: text)
            .textSelection(.enabled)
            .padding(.horizontal, 16)
            .padding(.vertical, 11)
            .background(.tint.opacity(0.14), in: .rect(cornerRadius: 20))
            .padding(.leading, 30)
            .frame(maxWidth: .infinity, alignment: .trailing)
    }
}
