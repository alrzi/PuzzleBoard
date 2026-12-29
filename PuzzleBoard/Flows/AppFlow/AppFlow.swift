// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Appearance
import BoardUI
import Domain
import Observation
import StatisticsAssistant
import TrainingHome

@Observable
final class AppFlow {
    private enum Presentation {
        case navigation(AppNavigation)
        case appearance(AppearanceViewModel)
    }

    private let publisher: any DailyProgressPublishing
    private let appearanceManager: any BoardAppearanceManaging
    private let appearanceFactory: AppearanceFactory
    private let assistantFactory: StatisticsAssistantFactory

    private var presentation = Presentation.navigation(AppNavigation())

    private(set) var boardAppearance: BoardAppearance?
    let home: TrainingHomeViewModel
    let training: TrainingFlow

    var navigation: AppNavigation? {
        guard case let .navigation(navigation) = presentation else {
            return nil
        }
        return navigation
    }

    var appearance: AppearanceViewModel? {
        guard case let .appearance(model) = presentation else {
            return nil
        }
        return model
    }

    var currentRouteModel: AppFlowRouteModel? {
        navigation?.currentRouteModel
    }

    init(
        publisher: any DailyProgressPublishing,
        appearanceManager: any BoardAppearanceManaging,
        appearanceFactory: AppearanceFactory,
        homeFactory: TrainingHomeFactory,
        flowFactory: AppFlowFactory,
        assistantFactory: StatisticsAssistantFactory,
    ) {
        self.publisher = publisher
        self.appearanceManager = appearanceManager
        self.appearanceFactory = appearanceFactory
        training = flowFactory.makeTrainingFlow()
        self.assistantFactory = assistantFactory
        home = homeFactory.viewModel()
        disciplineSelected(.chess)
    }

    func model(for route: AppFlowRoute) -> AppFlowRouteModel? {
        navigation?.routes.value(for: route)
    }

    func screenAppeared() async {
        await publisher.publishToday()
    }

    func appearanceObservationStarted() async {
        for await current in appearanceManager.appearanceSequence {
            guard !Task.isCancelled else {
                return
            }
            boardAppearance = current
        }
    }

    func appearanceTapped() {
        guard let navigation, navigation.path.isEmpty else {
            return
        }
        presentation = .appearance(appearanceFactory.viewModel())
    }

    func appearanceDismissed() {
        guard case .appearance = presentation else {
            return
        }
        presentation = .navigation(AppNavigation())
    }

    func disciplineSelected(_ selection: Discipline) {
        guard let navigation, navigation.path.isEmpty else {
            return
        }
        training.open(selection)
        navigation.routes.show(.practice(selection, training))
    }

    func trainingEventReceived(_ event: TrainingFlow.Event) {
        guard case let .practice(_, active) = currentRouteModel else {
            return
        }
        switch event {
        case .trackExhausted:
            if active.hasExhaustedTrack {
                navigation?.path = []
            }
        }
    }

    func assistantPracticeTapped(_ series: TrainingSeries, from assistantID: ObjectIdentifier) {
        guard case let .assistant(model) = currentRouteModel, ObjectIdentifier(model) == assistantID else {
            return
        }
        training.openSeries(series)
        navigation?.routes.show(.practice(series.discipline, training))
    }

    func homeInputTapped() {
        openAssistant(initialInput: .keyboard)
    }

    func homeVoiceTapped() {
        openAssistant(initialInput: .voice)
    }

    func homeChatTapped() {
        openAssistant(initialInput: nil)
    }

    func assistantDoneTapped() {
        guard case .assistant = currentRouteModel else {
            return
        }
        navigation?.path.removeLast()
    }

    private func openAssistant(initialInput: ChatInput?) {
        guard let navigation, navigation.path.isEmpty else {
            return
        }
        let assistant = assistantFactory.viewModel(initialInput: initialInput)
        navigation.routes.show(.assistant(assistant))
    }
}
