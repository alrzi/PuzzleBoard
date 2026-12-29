// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation
import Synchronization
import Testing

final nonisolated class PracticeTestClock: Clock {
    typealias Instant = ContinuousClock.Instant

    private struct State {
        var now = ContinuousClock.now
        var timers: [UUID: (deadline: Instant, wake: AsyncStream<Void>.Continuation)] = [:]
    }

    private let state = Mutex(State())

    let minimumResolution = Duration.nanoseconds(1)

    var now: Instant {
        state.withLock { $0.now }
    }

    func sleep(until deadline: Instant, tolerance _: Duration?) async throws {
        try Task.checkCancellation()
        let id = UUID()
        let (stream, wake) = AsyncStream<Void>.makeStream()
        let waiting = state.withLock { state in
            guard state.now < deadline else {
                return false
            }
            state.timers[id] = (deadline, wake)
            return true
        }
        guard waiting else {
            return
        }
        defer { state.withLock { $0.timers[id] = nil } }
        var iterator = stream.makeAsyncIterator()
        _ = await iterator.next()
        try Task.checkCancellation()
    }

    func advance(by duration: Duration) {
        let due = state.withLock { state in
            state.now = state.now.advanced(by: duration)
            return state.timers.values.filter { $0.deadline <= state.now }
        }
        for timer in due {
            timer.wake.finish()
        }
    }

    func hasTimer(in duration: Duration) -> Bool {
        state.withLock { state in
            state.timers.values.contains { $0.deadline == state.now.advanced(by: duration) }
        }
    }
}

/// Only the failure timeout uses wall time. The scenario advances through explicit clock steps.
@MainActor
func waitForPractice(_ condition: () -> Bool) async throws {
    let deadline = ContinuousClock.now + .seconds(2)
    while !condition(), ContinuousClock.now < deadline {
        try Task.checkCancellation()
        await Task.yield()
    }
    try #require(condition(), "The practice task did not reach the expected state")
}
