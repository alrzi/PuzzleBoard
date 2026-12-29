// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import SwiftUI

struct PracticeAnalysisLegend: View {
    let isEmpty: Bool

    var body: some View {
        Label(
            isEmpty ? .noHangingPieces : .hangingPiecesLegend,
            systemImage: SystemSymbol.exclamationmarkCircleFill.rawValue,
        )
        .font(.footnote)
    }
}
