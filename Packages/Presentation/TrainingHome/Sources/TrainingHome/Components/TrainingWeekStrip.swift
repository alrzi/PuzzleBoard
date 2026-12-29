// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import Domain
import SwiftUI

struct TrainingWeekStrip: View {
    @Environment(\.dynamicTypeSize)
    private var typeSize

    let week: TrainingWeek

    var body: some View {
        let columns = typeSize.isAccessibilitySize ? 3 : typeSize >= .xxLarge ? 4 : 7
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: columns)) {
            ForEach(week.days) { day in
                if let solved = day.solved {
                    TrainingDayRing(day: day, isToday: day.date == week.today)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(Text(day.date, format: .dateTime.weekday(.wide).day().month()))
                        .accessibilityValue(Text(TrainingCountText.puzzles(solved)))
                }
                else {
                    TrainingDayRing(day: day, isToday: false)
                        .accessibilityHidden(true)
                }
            }
        }
    }
}

private struct TrainingDayRing: View {
    @Environment(\.boardPalette)
    private var palette

    @ScaledMetric(relativeTo: .footnote)
    private var diameter: CGFloat = 34

    let day: TrainingWeek.Day
    let isToday: Bool

    var body: some View {
        let count = day.solved ?? 0
        let fraction = DailyTraining.fraction(solved: count)
        let reached = fraction == 1
        VStack(spacing: 5) {
            ZStack {
                if count > 0, !reached {
                    Circle().strokeBorder(Color.secondary.opacity(0.25), lineWidth: 2.5)
                    Circle()
                        .inset(by: 1.25)
                        .trim(from: 0, to: fraction)
                        .stroke(palette.accent, style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                }
                else {
                    Circle().fill(reached ? palette.accent : Color.secondary.opacity(0.11))
                }
                if let solved = day.solved {
                    Text(solved, format: .number)
                        .font(.footnote.weight(.semibold))
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .padding(3)
                        .foregroundStyle(reached ? BoardPalette.panel : count > 0 ? Color.primary : Color.secondary)
                }
            }
            .frame(maxWidth: diameter, maxHeight: diameter)
            .aspectRatio(1, contentMode: .fit)
            Text(day.date, format: .dateTime.weekday(.abbreviated))
                .font(.caption.weight(isToday ? .bold : .regular))
                .foregroundStyle(isToday ? palette.accent : Color.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .opacity(day.solved == nil ? 0.45 : 1)
        .frame(maxWidth: .infinity, minHeight: 44)
    }
}
