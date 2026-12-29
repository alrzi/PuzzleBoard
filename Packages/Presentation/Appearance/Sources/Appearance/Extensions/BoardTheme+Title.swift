// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation

extension BoardTheme {
    var title: LocalizedStringResource {
        switch self {
        case .forest: .forest
        case .ocean: .ocean
        case .plum: .plum
        case .cherry: .cherry
        case .terracotta: .terracotta
        case .turquoise: .turquoise
        case .indigo: .indigo
        case .graphite: .graphite
        case .walnut: .walnut
        case .amber: .amber
        }
    }
}
