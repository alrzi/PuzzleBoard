// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI

@Schema
package struct PieceSample: Generable {
    package enum Kind: String, CaseIterable, Generable {
        case pawn
        case knight
        case bishop
        case rook
        case queen
        case king
        case man
        case crowned
    }

    package let piece: Kind
    package let label: String
    package let rate: SampleRate

    package init(piece: Kind, label: String, rate: SampleRate) {
        self.piece = piece
        self.label = label
        self.rate = rate
    }
}
