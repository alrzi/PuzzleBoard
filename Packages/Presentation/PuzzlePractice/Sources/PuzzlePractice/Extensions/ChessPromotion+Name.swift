// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation

extension ChessPromotion {
    var name: LocalizedStringResource {
        switch self {
        case .queen: .queen
        case .rook: .rook
        case .bishop: .bishop
        case .knight: .knight
        }
    }
}
