// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import Domain
import SwiftUI

struct TrainingSetupView: View {
    enum Event {
        case closeTapped
        case startTapped(TrainingSeries)
        case reviewTapped
    }

    @Environment(\.dynamicTypeSize)
    private var typeSize

    @Environment(\.verticalSizeClass)
    private var verticalSizeClass

    private var detents: Set<PresentationDetent> {
        if viewModel.phase.showsResults {
            return [.large]
        }
        guard verticalSizeClass != .compact, typeSize < .xxLarge else {
            return [.large]
        }
        let rows = (viewModel.draft.available.count + 1) / 3
        return [.height(236 + CGFloat(rows) * ThemeGrid.rowHeight), .large]
    }

    let viewModel: TrainingSetupViewModel
    let onEventReceived: (Event) -> Void

    var body: some View {
        let title: LocalizedStringResource = if viewModel.phase.showsResults {
            BoardNotation.name(of: viewModel.draft.discipline)
        }
        else {
            TrainingSeries.themesTitle
        }
        let compact = verticalSizeClass == .compact
        let sideBySide = compact && !typeSize.isAccessibilitySize
        let inlineStart = compact || typeSize.isAccessibilitySize
        let layout = sideBySide
            ? AnyLayout(HStackLayout(spacing: 16))
            : AnyLayout(VStackLayout(spacing: 16))
        Group {
            switch viewModel.phase {
            case let .results(run):
                SeriesResults(run: run, onNewTapped: viewModel.newSeriesTapped) {
                    onEventReceived(.reviewTapped)
                }

            case .loading:
                ProgressView(.setupLoad)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

            case .failed:
                SetupFailure(onRetryTapped: viewModel.retryTapped)

            case let .ready(inventory):
                let draft = viewModel.draft
                ScrollView {
                    layout {
                        ThemeGrid(
                            draft: draft,
                            inventory: inventory,
                            onThemeTapped: viewModel.themeTapped,
                            onAllTapped: viewModel.allTapped,
                        )
                        VStack(spacing: 12) {
                            SeriesOptions(
                                draft: draft,
                                inventory: inventory,
                                onDifficultySelected: viewModel.difficultySelected,
                                onLengthSelected: viewModel.lengthSelected,
                            )
                            if inlineStart {
                                SeriesStartButton(
                                    title: viewModel.primaryTitle,
                                    enabled: viewModel.canStart,
                                    onStartTapped: startTapped,
                                )
                            }
                        }
                        .containerRelativeFrame(sideBySide ? .horizontal : [], count: 3, span: 1, spacing: 16)
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 6)
                }
                .defaultScrollAnchor(compact ? .center : .top, for: .alignment)
                .scrollBounceBehavior(.basedOnSize)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !inlineStart, case .ready = viewModel.phase {
                SeriesStartButton(
                    title: viewModel.primaryTitle,
                    enabled: viewModel.canStart,
                    onStartTapped: startTapped,
                )
                .padding(.horizontal, 16)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(BoardPalette.background)
        .navigationTitle(Text(title))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button(.setupClose) { onEventReceived(.closeTapped) }
                    .accessibilityIdentifier("setup-close")
            }
        }
        .presentationDetents(detents)
        .presentationDragIndicator(.visible)
        .task(id: viewModel.loadAttempt) { await viewModel.screenLoadTaskStarted() }
    }

    private func startTapped() {
        if let series = viewModel.startTapped() {
            onEventReceived(.startTapped(series))
        }
    }
}

private struct SetupFailure: View {
    let onRetryTapped: () -> Void

    var body: some View {
        ContentUnavailableView {
            Label(.setupError, systemImage: SystemSymbol.squareGrid3x3.rawValue)
        } actions: {
            Button(.setupRetry, action: onRetryTapped)
                .buttonStyle(.glass)
                .tint(.primary)
        }
    }
}

private extension TrainingSetupViewModel.Phase {
    var showsResults: Bool {
        if case .results = self {
            return true
        }
        return false
    }
}
