// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation

extension PlayerPieceSet {
    var title: LocalizedStringResource {
        switch self {
        case .classic: .classic
        case .madagascar: .madagascar
        case .kungFuPanda: .kungFuPanda
        }
    }
}
