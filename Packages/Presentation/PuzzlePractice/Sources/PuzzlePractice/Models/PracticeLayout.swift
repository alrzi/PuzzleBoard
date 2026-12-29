// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import SwiftUI

struct PracticeLayout {
    let heading: PracticeTitle.Input
    let sideBySide: Bool
    let reservesHeaderSpace: Bool
    let topInset: CGFloat
    let bottomInset: CGFloat
    let sidePanel: PracticeSidePanel

    var detailsInsets: EdgeInsets {
        let side = sideBySide ? PracticeTitleAppearance.glowOutset : 16
        let top = sideBySide ? PracticeTitleAppearance.glowOutset : 12
        return EdgeInsets(top: top, leading: side, bottom: sideBySide ? 0 : 12, trailing: side)
    }

    var buttonInsets: EdgeInsets {
        sideBySide ? EdgeInsets() : EdgeInsets(top: 0, leading: 16, bottom: 8, trailing: 16)
    }

    var sections: AnyLayout {
        sideBySide ? AnyLayout(HStackLayout(spacing: 20)) : AnyLayout(VStackLayout(spacing: 0))
    }

    init(
        board: PracticeBoardModel,
        controls: PracticeControlsModel,
        run: TrainingSeriesRun?,
        usesSideNavigation: Bool,
        typeSize: DynamicTypeSize,
    ) {
        let insets = controls.safeAreaInsets
        let symmetricInset = max(8, insets.bottom)
        sideBySide = usesSideNavigation || controls.isLandscape
        reservesHeaderSpace = !usesSideNavigation && !typeSize.isAccessibilitySize
        topInset = usesSideNavigation ? symmetricInset : 12
        bottomInset = usesSideNavigation ? symmetricInset - insets.bottom : 12
        heading = PracticeTitle.Input(
            puzzle: board.puzzle,
            run: run,
            turnTitle: board.turnTitle,
            whiteToMove: board.whiteToMove,
            moveProgress: board.moveProgress,
            phase: controls.titlePhase,
        )
        sidePanel = PracticeSidePanel(
            navigationInset: usesSideNavigation ? max(0, insets.top - symmetricInset) : 0,
            discipline: board.puzzle.discipline,
            showsNavigation: usesSideNavigation,
            isLandscape: sideBySide,
        )
    }
}
