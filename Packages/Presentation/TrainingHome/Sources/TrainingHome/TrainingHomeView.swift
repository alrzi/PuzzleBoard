// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import Domain
import SwiftUI

struct TrainingHomeView: View {
    enum Event {
        case disciplineSelected(Discipline)
        case appearanceTapped
        case inputTapped
        case voiceTapped
        case chatTapped
    }

    @Environment(\.scenePhase)
    private var scenePhase

    @Environment(\.horizontalSizeClass)
    private var horizontalSizeClass

    @Environment(\.verticalSizeClass)
    private var verticalSizeClass

    @Environment(\.dynamicTypeSize)
    private var typeSize

    let viewModel: TrainingHomeViewModel
    let onEventReceived: (Event) -> Void

    var body: some View {
        let compactHeight = verticalSizeClass == .compact
        let twoColumns = (horizontalSizeClass == .regular || compactHeight) && typeSize < .xxLarge
        let layout = twoColumns
            ? AnyLayout(HStackLayout(alignment: .top, spacing: 20))
            : AnyLayout(VStackLayout(alignment: .leading, spacing: 16))
        ZStack {
            switch viewModel.loadState {
            case .loading:
                ProgressView(.loadingPuzzles)

            case .failure:
                ContentUnavailableView {
                    Label(.couldntLoadPuzzles, systemImage: SystemSymbol.squareGrid3x3.rawValue)
                } actions: {
                    Button(.tryAgain, action: viewModel.retryTapped)
                }

            case let .content(overview):
                ScrollView {
                    layout {
                        VStack(alignment: .leading, spacing: 16) {
                            if !compactHeight {
                                TrainingHeading { onEventReceived(.appearanceTapped) }
                            }
                            DailyProgressView(week: overview.week)
                        }
                        .frame(maxWidth: .infinity)
                        TrackListView(model: viewModel.trackList) { onEventReceived(.disciplineSelected($0)) }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, compactHeight ? 0 : 12)
                    .padding(.bottom, 12)
                    .frame(maxWidth: .infinity)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .safeAreaBar(edge: .bottom, spacing: 0) {
            HomeComposer(
                onChatTapped: { onEventReceived(.chatTapped) },
                onInputTapped: { onEventReceived(.inputTapped) },
                onVoiceTapped: { onEventReceived(.voiceTapped) },
            )
            .padding(.horizontal, 16)
            .padding(.vertical, compactHeight ? 4 : 8)
            .frame(maxWidth: .infinity)
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .background(BoardPalette.background)
        .navigationTitle(compactHeight ? Text(.training) : Text(.games))
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(compactHeight ? .visible : .hidden, for: .navigationBar)
        .toolbar {
            if compactHeight {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { onEventReceived(.appearanceTapped) } label: {
                        Label(.appearance, systemImage: SystemSymbol.paintpalette.rawValue)
                    }
                    .tint(.primary)
                    .accessibilityIdentifier("appearance")
                }
            }
        }
        .task { await viewModel.downloadUpdatesStarted() }
        .task(id: viewModel.loadAttempt) { await viewModel.screenLoadTaskStarted() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                viewModel.dayMayHaveChanged()
            }
        }
        .onCalendarDayChanged(perform: viewModel.dayMayHaveChanged)
    }
}
