// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import SwiftUI

@Component(
    name: "pieceProfile",
    description: "Error rate by piece in chess or draughts. Include only observed pieces with localized names and mistakes over decisions.",
)
package struct PieceProfile: NativeUIComponent, InteractiveElement {
    package let title: String
    @Guide(.minCount(1), .maxCount(8))
    package let values: [PieceSample]

    package var body: some View {
        PieceProfileGrid(profile: self)
    }

    package init(title: String, values: [PieceSample]) throws {
        guard (1...8).contains(values.count), Set(values.map(\.piece)).count == values.count else {
            throw UIIssue(path: UIPath(Field.values), reason: .distinctPieces)
        }
        for (index, item) in values.enumerated() {
            try item.rate.validate(at: UIPath(Field.values)[index].appending(PieceSample.Field.rate))
        }
        self.title = title
        self.values = values
    }
}
