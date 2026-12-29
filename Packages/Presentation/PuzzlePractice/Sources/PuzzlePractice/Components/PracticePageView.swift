// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import SwiftUI

struct PracticePageView<Board: View, Details: View, Actions: View>: View {
    @Environment(\.dynamicTypeSize)
    private var typeSize

    let layout: PracticeLayout
    @ViewBuilder let board: () -> Board
    @ViewBuilder let details: () -> Details
    @ViewBuilder let actions: () -> Actions

    var body: some View {
        let sideNavigation = layout.sidePanel.showsNavigation
        let landscape = layout.sideBySide
        let stacked = landscape || typeSize >= .xxLarge
        let buttons = stacked
            ? AnyLayout(VStackLayout(spacing: 6))
            : AnyLayout(HStackLayout(spacing: 8))
        layout.sections {
            if !landscape {
                if typeSize.isAccessibilitySize {
                    Text(BoardNotation.name(of: layout.sidePanel.discipline))
                        .font(.headline)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 16)
                }
                PracticeTitle(input: layout.heading, reservesHeaderSpace: layout.reservesHeaderSpace)
                    .padding(.horizontal, 12)
                    .padding(.top, 8)
            }
            board()
                .padding([.horizontal, .top], landscape ? 0 : 12)
                .layoutPriority(1)
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 8) {
                    if sideNavigation || (landscape && typeSize.isAccessibilitySize) {
                        Text(BoardNotation.name(of: layout.sidePanel.discipline))
                            .font(.headline)
                    }
                    if landscape {
                        PracticeTitle(input: layout.heading, reservesHeaderSpace: layout.reservesHeaderSpace)
                            .padding(.bottom, 4)
                    }
                    details()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(layout.detailsInsets)
                .padding([.horizontal, .top], landscape ? -PracticeTitleAppearance.glowOutset : 0)
                Spacer(minLength: landscape ? 12 : 0)
                buttons { actions() }
                    .padding(layout.buttonInsets)
            }
            .modifier(PracticeScrolling(enabled: landscape))
            .modifier(layout.sidePanel)
        }
        .padding(.horizontal, landscape ? 12 : 0)
        .padding(.top, landscape ? layout.topInset : 0)
        .padding(.bottom, landscape ? layout.bottomInset : 0)
    }
}
