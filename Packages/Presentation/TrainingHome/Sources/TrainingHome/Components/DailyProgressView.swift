// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import Domain
import SwiftUI

struct DailyProgressView: View {
    @Environment(\.boardPalette)
    private var palette

    let week: TrainingWeek

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 14) {
                Text(.statistics)
                    .font(.headline)
                    .accessibilityAddTraits(.isHeader)
                WeeklyTotals(week: week)
                Capsule()
                    .fill(palette.accent)
                    .scaleEffect(x: DailyTraining.fraction(solved: week.todayCount), anchor: .leading)
                    .frame(height: 5)
                    .background(palette.accent.opacity(0.12), in: Capsule())
                    .accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .accessibilityIdentifier("daily-summary")
            TrainingWeekStrip(week: week)
                .padding(.horizontal, 10)
                .padding(.vertical, 16)
        }
        .background(BoardPalette.panel)
        .clipShape(.rect(cornerRadius: 22))
    }
}

private struct WeeklyTotals: View {
    @Environment(\.boardPalette)
    private var palette

    @Environment(\.dynamicTypeSize)
    private var typeSize

    let week: TrainingWeek

    var body: some View {
        let stacked = typeSize >= .xxLarge
        let layout = stacked
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 6))
        layout {
            WeeklyMetric(
                value: metricValue(.dayProgress(week.todayCount, DailyTraining.goal)),
                caption: .today,
                alignment: .leading,
            )
            .foregroundStyle(palette.accent)
            WeeklyMetric(
                value: AttributedString(week.total.formatted()),
                caption: .thisWeek,
                alignment: stacked ? .leading : .center,
            )
            WeeklyMetric(
                value: metricValue(.streakDays(week.streak)),
                caption: .inARow,
                alignment: stacked ? .leading : .trailing,
            )
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func metricValue(_ resource: LocalizedStringResource) -> AttributedString {
        var value = AttributedString(localized: resource)
        if let suffix = value.characters.firstIndex(where: \.isLetter) {
            value[suffix...].font = .body.weight(.semibold)
        }
        return value
    }
}

private struct WeeklyMetric: View {
    @Environment(\.dynamicTypeSize)
    private var typeSize

    let value: AttributedString
    let caption: LocalizedStringResource
    let alignment: HorizontalAlignment

    var body: some View {
        VStack(alignment: alignment, spacing: 3) {
            Text(caption)
                .font(.footnote)
                .foregroundStyle(Color.secondary)
                .minimumScaleFactor(0.8)
            Text(value)
                .font(.title.bold())
                .monospacedDigit()
                .minimumScaleFactor(0.65)
        }
        .lineLimit(typeSize >= .xxLarge ? nil : 1)
        .frame(maxWidth: .infinity, alignment: Alignment(horizontal: alignment, vertical: .center))
        .accessibilityElement(children: .combine)
    }
}
