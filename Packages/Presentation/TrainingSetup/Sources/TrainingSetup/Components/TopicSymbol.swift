// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import SwiftUI

nonisolated struct TopicSymbol: Shape {
    let theme: TrainingTheme

    func path(in rect: CGRect) -> Path {
        var path = Path()
        func line(_ points: (Int, Int)...) {
            path.addLines(points.map { CGPoint(x: $0.0, y: $0.1) })
        }
        switch theme {
        case .fork:
            line((32, 51), (32, 35), (12, 15))
            line((32, 35), (52, 15))
            line((12, 27), (12, 15), (24, 15))
            line((40, 15), (52, 15), (52, 27))
            path.addEllipse(in: CGRect(x: 28, y: 47, width: 8, height: 8))

        case .pin:
            line((11, 53), (53, 11))
            line((41, 11), (53, 11), (53, 23))
            path.addEllipse(in: CGRect(x: 23, y: 25, width: 16, height: 16))
            line((9, 41), (23, 55))

        case .mate:
            line((32, 5), (32, 20))
            line((25, 11), (39, 11))
            line((19, 45), (10, 25))
            path.addQuadCurve(to: CGPoint(x: 32, y: 25), control: CGPoint(x: 10, y: 12))
            path.addQuadCurve(to: CGPoint(x: 54, y: 25), control: CGPoint(x: 54, y: 12))
            line((54, 25), (45, 45), (19, 45))
            line((17, 52), (47, 52))

        case .attack:
            line((17, 42), (43, 16), (55, 12), (51, 24), (25, 50))
            line((13, 34), (31, 52))
            line((21, 43), (10, 54))

        case .defense, .safety:
            line((32, 7), (52, 16), (52, 29))
            path.addQuadCurve(to: CGPoint(x: 32, y: 56), control: CGPoint(x: 52, y: 46))
            path.addQuadCurve(to: CGPoint(x: 12, y: 29), control: CGPoint(x: 12, y: 46))
            line((12, 29), (12, 16), (32, 7), (32, 56))
            line((13, 27), (51, 27))

        case .combination:
            line((8, 47), (23, 47), (23, 17), (40, 17))
            line((33, 10), (40, 17), (33, 24))
            line((41, 28), (41, 46), (54, 46))
            line((47, 39), (54, 46), (47, 53))

        case .endgame:
            line((16, 55), (16, 9))
            line((16, 12), (34, 9), (52, 15), (52, 37), (34, 31), (16, 34))
            line((9, 55), (23, 55))

        case .promotion, .kings:
            line((13, 12), (20, 31), (44, 31), (51, 12), (39, 21), (32, 8), (25, 21), (13, 12))
            line((17, 36), (47, 36))
            if theme == .promotion {
                line((32, 56), (32, 43))
                line((25, 50), (32, 43), (39, 50))
            }
            else {
                path.addEllipse(in: CGRect(x: 12, y: 42, width: 40, height: 12))
            }

        case .capture:
            path.addEllipse(in: CGRect(x: 20, y: 31, width: 24, height: 24))
            line((8, 37), (32, 10), (56, 37))
            line((42, 37), (56, 37), (56, 23))
        }
        return path.applying(CGAffineTransform(scaleX: rect.width / 64, y: rect.height / 64))
    }
}
