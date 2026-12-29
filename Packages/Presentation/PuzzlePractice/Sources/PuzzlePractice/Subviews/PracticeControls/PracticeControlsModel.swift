// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation
import Observation
import SwiftUI

@Observable
final class PracticeControlsModel {
    struct Buttons {
        let isComplete: Bool
        let canChangePuzzle: Bool
        let isLast: Bool
        let pendingAction: PracticePuzzleAction?
    }

    struct Request: Identifiable, Equatable {
        let id = UUID()
        let action: PracticePuzzleAction
    }

    enum TitlePhase {
        case waiting
        case appearing
        case visible
    }

    private let clock: any Clock<Duration>
    @ObservationIgnored private var isPreparingAction = false
    private(set) var titlePhase = TitlePhase.waiting

    private(set) var request: Request?
    private(set) var isLandscape = false
    private(set) var safeAreaInsets = EdgeInsets()

    var isChangingPuzzle: Bool {
        request != nil
    }

    init(clock: any Clock<Duration>) {
        self.clock = clock
    }

    func buttons(isComplete: Bool, canChangePuzzle: Bool, run: TrainingSeriesRun?) -> Buttons {
        Buttons(
            isComplete: isComplete,
            canChangePuzzle: canChangePuzzle && !isChangingPuzzle,
            isLast: run.map { $0.entries.count + 1 == $0.length } ?? false,
            pendingAction: request?.action,
        )
    }

    func puzzleActionTapped(_ action: PracticePuzzleAction, canChangePuzzle: Bool) {
        guard request == nil, canChangePuzzle else {
            return
        }
        request = Request(action: action)
    }

    func puzzleActionTaskStarted(
        prepare: (PracticePuzzleAction) async -> Bool,
        onPuzzleActionDidPrepare: (PracticePuzzleAction) -> Void,
    ) async {
        guard let request, !isPreparingAction, !Task.isCancelled else {
            return
        }
        isPreparingAction = true
        let ready = await prepare(request.action)
        guard self.request == request else {
            return
        }
        guard ready, !Task.isCancelled else {
            self.request = nil
            isPreparingAction = false
            return
        }
        // Keep the action visible until the next board is ready.
        onPuzzleActionDidPrepare(request.action)
    }

    func titleAppearanceTaskStarted() async {
        guard titlePhase == .waiting else {
            return
        }
        // Let the navigation push settle before drawing attention to the side to move.
        try? await clock.sleep(for: .milliseconds(500))
        guard !Task.isCancelled, titlePhase == .waiting else {
            return
        }
        titlePhase = .appearing
        try? await clock.sleep(for: .milliseconds(950))
        if !Task.isCancelled {
            finishTitleAppearance()
        }
    }

    func finishTitleAppearance() {
        titlePhase = .visible
    }

    func screenDidDisappear() {
        reset()
    }

    func reset() {
        titlePhase = .waiting
        request = nil
        isPreparingAction = false
    }

    func viewportChanged(isLandscape: Bool) {
        self.isLandscape = isLandscape
    }

    func safeAreaInsetsChanged(_ insets: EdgeInsets) {
        safeAreaInsets = insets
    }
}
