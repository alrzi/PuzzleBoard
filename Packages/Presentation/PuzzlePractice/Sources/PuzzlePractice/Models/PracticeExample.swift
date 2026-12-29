// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation

enum PracticeExample {
    case loading(UUID, Puzzle)
    case playing(PracticeBoardModel)
    case unavailable
    case failure

    var board: PracticeBoardModel? {
        guard case let .playing(board) = self else {
            return nil
        }
        return board
    }

    var requestID: UUID? {
        guard case let .loading(id, _) = self else {
            return nil
        }
        return id
    }
}
