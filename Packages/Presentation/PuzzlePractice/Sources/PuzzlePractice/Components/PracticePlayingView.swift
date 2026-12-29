// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import SwiftUI

struct PracticePlayingView<Board: View, Details: View, Actions: View>: View {
    let layout: PracticeLayout
    @ViewBuilder let board: () -> Board
    @ViewBuilder let details: () -> Details
    @ViewBuilder let actions: () -> Actions

    var body: some View {
        PracticePageView(layout: layout, board: board, details: details, actions: actions)
            .modifier(PracticeScrolling(enabled: !layout.sideBySide))
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .ignoresSafeArea(.container, edges: layout.sidePanel.showsNavigation ? .top : [])
            .background(BoardPalette.background)
    }
}
