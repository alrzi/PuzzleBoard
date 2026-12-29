// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation
@testable import StatisticsAssistant
import SwiftUI
import Testing

@Suite("Loading animation")
struct KnightSequenceTests {
    @Test
    func `every cycle follows legal jumps to the peak and returns to the next start`() {
        // Given
        let sequence = KnightSequence()
        var routes = Set<[CGPoint]>()
        for index in 0..<100 {
            let start = Double(index) * KnightSequence.duration

            // When
            let frame = sequence.frame(at: start)
            let end = sequence.frame(at: start + KnightSequence.duration - 0.001)
            let next = sequence.frame(at: start + KnightSequence.duration)
            routes.insert(frame.path)

            // Then
            #expect(Set(frame.path.map(\.x)).count == 4)
            #expect(frame.path.last?.y == 0)
            #expect(frame.path != next.path)
            #expect(frame.chart != next.chart)
            #expect(end.knight == next.knight)
            for step in 1..<frame.path.count {
                let from = frame.path[step - 1]
                let to = frame.path[step]
                #expect(abs(from.x - to.x) * abs(from.y - to.y) == 2)
            }
        }
        #expect(routes.count == 14)
    }

    @Test
    func `the first chart is columns and long waits show all three charts`() {
        // Given
        let sequence = KnightSequence()

        // When
        let initial = sequence.frame(at: 0)

        // Then
        #expect(initial.chart == .columns)

        // When
        let charts = (0..<3).map { sequence.frame(at: Double($0) * KnightSequence.duration).chart }

        // Then
        #expect(Set(charts) == Set(KnightFrame.Chart.allCases))
    }
}
