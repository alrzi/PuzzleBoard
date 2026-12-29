// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import SwiftUI

struct KnightIllustration: View {
    @Environment(\.boardPalette)
    private var palette

    let frame: KnightFrame

    var body: some View {
        Canvas(renderer: KnightDrawing(frame: frame, palette: palette).draw)
            .frame(maxWidth: 160, maxHeight: 192)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
