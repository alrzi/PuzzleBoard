// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

/// Each landing determines the height of one column. The knight finishes on the peak.
struct KnightSequence {
    private struct Route {
        let path: [CGPoint]
        let columns: [CGPoint]
    }

    private static let routes: [Route] = {
        var results: [Route] = []
        var path: [CGPoint] = []
        func visit(usedFiles: Int) {
            if path.count == 4 {
                results.append(Route(path: path, columns: path.sorted { $0.x < $1.x }))
                return
            }
            let rows = path.count == 3 ? 0...0 : 1...3
            for index in 0..<(4 * rows.count) {
                let file = index / rows.count
                let bit = 1 << file
                guard usedFiles & bit == 0 else {
                    continue
                }
                let x = CGFloat(file)
                let y = CGFloat(rows.lowerBound + index % rows.count)
                if let from = path.last, abs(x - from.x) * abs(y - from.y) != 2 {
                    continue
                }
                path.append(CGPoint(x: x, y: y))
                visit(usedFiles: usedFiles | bit)
                path.removeLast()
            }
        }
        visit(usedFiles: 0)
        return results
    }()

    static let duration = 5.0

    private let paths = Self.routes.shuffled()
    private let charts: [KnightFrame.Chart] = [.columns] + [KnightFrame.Chart.line, .donut].shuffled()

    func frame(at seconds: TimeInterval) -> KnightFrame {
        let elapsed = max(0, seconds)
        let index = Int(elapsed / Self.duration)
        let route = paths[index % paths.count]
        return KnightFrame(
            path: route.path,
            columns: route.columns,
            nextStart: paths[(index + 1) % paths.count].path[0],
            chart: charts[index % charts.count],
            time: elapsed.truncatingRemainder(dividingBy: Self.duration),
        )
    }
}
