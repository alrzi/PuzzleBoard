// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain

public enum BoardHint: Equatable {
    case hidden
    case origin(Square)
    case result(Square)
    case route([Square])
}
