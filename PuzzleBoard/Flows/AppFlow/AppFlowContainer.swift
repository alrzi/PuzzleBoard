// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Appearance
import BoardUI
import StatisticsAssistant
import SwiftUI
import TrainingHome

struct AppFlowContainer: View {
    let flow: AppFlow

    var navigationPath: Binding<[AppFlowRoute]> {
        guard let active = flow.navigation else {
            return .constant([])
        }
        @Bindable var navigation = active
        return $navigation.path
    }

    var body: some View {
        ZStack {
            if let appearance = flow.boardAppearance {
                let palette = BoardPalette(theme: appearance.theme, accentOverride: appearance.accentOverride)
                NavigationStack(path: navigationPath) {
                    TrainingHomeFactory.view(
                        viewModel: flow.home,
                        onDisciplineSelected: flow.disciplineSelected,
                        onAppearanceTapped: flow.appearanceTapped,
                        onInputTapped: flow.homeInputTapped,
                        onVoiceTapped: flow.homeVoiceTapped,
                        onChatTapped: flow.homeChatTapped,
                    )
                    .navigationDestination(for: AppFlowRoute.self) { route in
                        switch flow.model(for: route) {
                        case let .practice(_, training):
                            TrainingFlowContainer(flow: training, onTrainingEventReceived: flow.trainingEventReceived)

                        case let .assistant(model):
                            let assistantID = ObjectIdentifier(model)
                            StatisticsAssistantFactory.view(
                                viewModel: model,
                                onPracticeTapped: { flow.assistantPracticeTapped($0, from: assistantID) },
                                onDoneTapped: flow.assistantDoneTapped,
                            )

                        case nil:
                            EmptyView()
                        }
                    }
                }
                .modifier(AppFlowSheets(flow: flow))
                .environment(\.boardPalette, palette)
                .environment(\.playerPieceSet, appearance.playerPieceSet)
                .tint(palette.accent)
            }
            else {
                BoardPalette.background
                    .ignoresSafeArea()
                    .overlay { PuzzleLoadIndicator() }
            }
        }
        .task { await flow.screenAppeared() }
        .task { await flow.appearanceObservationStarted() }
    }
}

private struct AppFlowSheets: ViewModifier {
    private var appearanceBinding: Binding<AppearanceViewModel?> {
        Binding(get: { flow.appearance }, set: { _ in flow.appearanceDismissed() })
    }

    let flow: AppFlow

    func body(content: Content) -> some View {
        content
            .sheet(item: appearanceBinding) { settings in
                NavigationStack {
                    AppearanceFactory.view(
                        viewModel: settings,
                        onDoneTapped: flow.appearanceDismissed,
                    )
                }
            }
    }
}
