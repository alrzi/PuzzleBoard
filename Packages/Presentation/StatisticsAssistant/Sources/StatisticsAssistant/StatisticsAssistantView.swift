// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import Domain
import SwiftUI

struct StatisticsAssistantView: View {
    enum Event {
        case doneTapped
        case practiceTapped(TrainingSeries)
    }

    @Environment(\.verticalSizeClass)
    private var verticalSizeClass

    @Environment(\.dynamicTypeSize)
    private var typeSize

    @FocusState private var isComposerFocused: Bool

    let viewModel: StatisticsAssistantViewModel
    let onEventReceived: (Event) -> Void

    var body: some View {
        let compact = verticalSizeClass == .compact
        let phase = viewModel.state
        let activeID = viewModel.report.activeID
        let composer = viewModel.composer
        let cancelReport: (() -> Void)? = activeID == nil ? nil : { viewModel.cancelReportTapped() }
        let showsOptions = composer.isEditing && activeID == nil
        Group {
            switch phase {
            case let .signedOut(message):
                StatisticsSignIn(message: message, onSignInTapped: viewModel.signInTapped)

            case .working(.restore), .working(.signIn), .working(.signOut), .browser:
                ProgressView()

            case let .review(message):
                Group {
                    if viewModel.report.messages.isEmpty {
                        StatisticsSuggestions(onSuggestionTapped: suggestionTapped)
                            .disabled(!composer.isEditing)
                    }
                    else {
                        StatisticsReportView(
                            model: viewModel.report,
                            onPracticeTapped: practiceTapped,
                        )
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(.rect)
                .onTapGesture { isComposerFocused = false }
                .safeAreaBar(edge: .bottom, spacing: 0) {
                    VStack(spacing: 0) {
                        if let message {
                            Text(message)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                                .padding(.horizontal)
                        }
                        QuestionComposerView(
                            model: composer,
                            questionFocus: $isComposerFocused,
                            onCancelReportTapped: cancelReport,
                            onSubmitted: viewModel.questionSubmitted,
                        )
                        .padding(.horizontal, typeSize.isAccessibilitySize ? 8 : 20)
                        .padding(.vertical, compact ? 4 : 10)
                        .onAppear(perform: composerAppeared)
                    }
                }
                .task(id: activeID) { await viewModel.reportStarted() }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(BoardPalette.background)
        .navigationTitle(Text(.assistantTitle))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if case .review = phase, showsOptions {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button(.closeChat) { onEventReceived(.doneTapped) }
                        Button(.signOutAction, role: .destructive, action: viewModel.signOutTapped)
                    } label: {
                        Label(.chatOptions, systemImage: SystemSymbol.personCircle.rawValue)
                    }
                }
            }
        }
        .task(id: phase.work) { await viewModel.workStarted() }
        .onDisappear { composer.cancelTapped() }
        .sheet(isPresented: Binding(
            get: {
                if case .browser = viewModel.state {
                    return true
                }
                return false
            },
            set: { isPresented in
                if !isPresented {
                    viewModel.browserDismissed()
                }
            },
        )) {
            if case let .browser(url) = viewModel.state {
                ChatGPTBrowserView(url: url)
            }
        }
    }

    private func practiceTapped(_ series: TrainingSeries) {
        isComposerFocused = false
        onEventReceived(.practiceTapped(series))
    }

    private func suggestionTapped(_ question: String) {
        isComposerFocused = false
        viewModel.composer.suggestionTapped(question)
    }

    private func composerAppeared() {
        viewModel.composerAppeared { isComposerFocused = true }
    }
}

private struct StatisticsSignIn: View {
    let message: LocalizedStringResource?
    let onSignInTapped: () -> Void

    var body: some View {
        ScrollView {
            StatisticsLogin(message: message, onSignInTapped: onSignInTapped)
                .frame(maxWidth: .infinity)
                .padding(20)
        }
        .defaultScrollAnchor(.top, for: .sizeChanges)
        .defaultScrollAnchor(.center, for: .alignment)
    }
}
