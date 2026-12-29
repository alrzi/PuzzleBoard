// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import SwiftUI

struct AppearanceSwatch: View {
    @Environment(\.boardPalette)
    private var palette

    let sample: BoardPalette
    let showsBoard: Bool
    let isSelected: Bool

    var body: some View {
        ZStack {
            if showsBoard {
                Grid(horizontalSpacing: 0, verticalSpacing: 0) {
                    GridRow {
                        sample.lightSquare
                        sample.darkSquare
                    }
                    GridRow {
                        sample.darkSquare
                        sample.lightSquare
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 9))
            }
            else {
                Circle().fill(sample.accent)
            }
            if isSelected {
                Image(systemName: SystemSymbol.checkmarkCircleFill.rawValue)
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(Color.white, Color.black.opacity(0.78))
                    .font(.title3)
                    .accessibilityHidden(true)
            }
        }
        .frame(width: 38, height: 38)
        .padding(3)
        .overlay {
            if isSelected {
                RoundedRectangle(cornerRadius: showsBoard ? 12 : 22)
                    .strokeBorder(palette.accent, lineWidth: 2)
            }
        }
    }
}
