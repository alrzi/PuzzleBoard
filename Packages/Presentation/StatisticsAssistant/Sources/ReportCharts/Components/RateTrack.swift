// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import SwiftUI

struct RateTrack: View {
    let reference: Double
    let value: Double
    let favorable: Trend.Favorable?
    let centered: Bool

    var body: some View {
        let better = (value > reference) == (favorable == .increase)
        let tint: Color = favorable == nil || value == reference ? .accentColor : better ? .teal : .orange
        Canvas { context, size in
            let middle = size.height / 2
            let length = max(0, size.width - 14)
            let start = 7 + reference * length
            let end = 7 + value * length
            context.fill(
                Path(CGRect(x: 7, y: middle - 1, width: length, height: 2)),
                with: .color(.secondary.opacity(0.22)),
            )
            if centered {
                context.fill(
                    Path(CGRect(x: start - 0.5, y: 0, width: 1, height: size.height)),
                    with: .color(.secondary),
                )
            }
            else {
                context.fill(
                    Path(CGRect(x: min(start, end), y: middle - 2, width: abs(start - end), height: 4)),
                    with: .color(tint),
                )
                context.stroke(
                    Path(ellipseIn: CGRect(x: start - 5, y: middle - 5, width: 10, height: 10)),
                    with: .color(.secondary),
                    lineWidth: 2,
                )
            }
            context.fill(
                Path(ellipseIn: CGRect(x: end - 5, y: middle - 5, width: 10, height: 10)),
                with: .color(tint),
            )
        }
        .frame(height: centered ? 26 : 16)
        .accessibilityHidden(true)
    }
}
