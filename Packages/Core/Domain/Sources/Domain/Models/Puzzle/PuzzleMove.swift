// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public struct PuzzleMove: Sendable {
    /// The first route follows the source. Other routes reach the same position
    /// by capturing the same pieces in a different order or landing differently.
    let routes: [[Square]]

    let promotion: ChessPromotion?

    public init(routes: [[Square]], promotion: ChessPromotion?) {
        self.routes = routes
        self.promotion = promotion
    }
}
