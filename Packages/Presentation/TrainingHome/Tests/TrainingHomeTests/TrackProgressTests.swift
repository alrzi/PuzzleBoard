// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Testing
@testable import TrainingHome

@Suite("Board size in the discipline list")
struct TrackProgressTests {
    @Test(arguments: [(Discipline.chess, nil as String?), (.russian, "8 × 8"), (.international, "10 × 10")])
    func `only draughts tracks show their board size`(discipline: Discipline, size: String?) {
        // Given
        let track = TrackProgress(discipline: discipline, solved: 2, total: 10)

        // When
        let boardSize = track.boardSize

        // Then
        #expect(boardSize == size)
        #expect(!track.detail.contains("×"))
    }
}
