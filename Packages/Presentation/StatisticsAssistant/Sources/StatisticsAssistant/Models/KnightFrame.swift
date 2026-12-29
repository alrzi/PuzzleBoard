// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

struct KnightFrame {
    enum Chart: CaseIterable {
        case columns
        case line
        case donut
    }

    let path: [CGPoint]
    let columns: [CGPoint]
    let nextStart: CGPoint
    let chart: Chart
    let time: TimeInterval

    var trace: Double {
        progress(from: 2.38, duration: 0.96) * (1 - progress(from: 3.95, duration: 0.58))
    }

    var knight: CGPoint {
        var point = center(path[0])
        for step in 1..<path.count {
            let fraction = progress(from: landing(step) - 0.43, duration: 0.43)
            point = leap(from: point, to: center(path[step]), progress: fraction, height: 13)
        }
        let peak = center(path[3])
        let target = chart == .donut ? CGPoint(x: 80, y: 96) : CGPoint(x: peak.x, y: 23)
        point = leap(from: point, to: target, progress: progress(from: 1.96, duration: 0.6), height: 5)
        return leap(from: point, to: center(nextStart), progress: progress(from: 4, duration: 0.84), height: 22)
    }

    func center(_ square: CGPoint) -> CGPoint {
        CGPoint(x: 29 + 34 * square.x, y: 45 + 34 * square.y)
    }

    func landing(_ step: Int) -> TimeInterval {
        step == 0 ? 0 : 0.68 + Double(step - 1) * 0.54
    }

    func progress(from start: TimeInterval, duration: TimeInterval) -> Double {
        let value = min(1, max(0, (time - start) / duration))
        return value * value * (3 - 2 * value)
    }

    private func leap(from start: CGPoint, to end: CGPoint, progress: Double, height: CGFloat) -> CGPoint {
        CGPoint(
            x: start.x + (end.x - start.x) * progress,
            y: start.y + (end.y - start.y) * progress - sin(.pi * progress) * height,
        )
    }
}
