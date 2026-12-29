// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import KeyValueStorage
import SwiftUI
import WidgetKit

@main
struct PuzzleBoardWidget: Widget {
    private let defaults: TrainingWidgetDefaults

    var body: some WidgetConfiguration {
        StaticConfiguration(
            kind: "alrzi.PuzzleBoard.training",
            provider: TrainingProvider(defaults: defaults),
        ) { entry in
            TrainingView(entry: entry)
                .containerBackground(.background, for: .widget)
        }
        .configurationDisplayName("Training today")
        .description("Track your daily puzzle goal.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }

    init() {
        let store = try? PreferencesStore.standard.scoped(to: TrainingWidgetDefaults.domain)
        defaults = TrainingWidgetDefaults(store: store ?? .inMemory())
    }
}

private struct TrainingEntry: TimelineEntry {
    let date: Date
    let solved: Int
    let goal: Int
}

private struct TrainingProvider: TimelineProvider {
    let defaults: TrainingWidgetDefaults

    func placeholder(in context: Context) -> TrainingEntry {
        TrainingEntry(date: .now, solved: 12, goal: 20)
    }

    func getSnapshot(in context: Context, completion: @escaping (TrainingEntry) -> Void) {
        completion(context.isPreview ? placeholder(in: context) : current())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<TrainingEntry>) -> Void) {
        let entry = current()
        let tomorrow = Calendar.current.dateInterval(of: .day, for: entry.date)?.end ?? entry.date
            .addingTimeInterval(3600)
        let reset = TrainingEntry(date: tomorrow, solved: 0, goal: entry.goal)
        completion(Timeline(entries: [entry, reset], policy: .after(tomorrow)))
    }

    private func current() -> TrainingEntry {
        let now = Date()
        let progress = defaults.progress(for: Calendar.current.startOfDay(for: now))
        return TrainingEntry(date: now, solved: progress.solved, goal: progress.goal)
    }
}

private struct TrainingView: View {
    @Environment(\.widgetFamily)
    private var family

    @Environment(\.dynamicTypeSize)
    private var typeSize

    let entry: TrainingEntry

    var body: some View {
        let compact = typeSize >= .xxLarge
        HStack(spacing: compact ? 10 : 24) {
            VStack(alignment: .leading, spacing: compact ? 4 : 8) {
                ViewThatFits(in: .horizontal) {
                    Label("Today", systemImage: "scope").fixedSize()
                    Text("Today")
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                .font(compact ? .subheadline.bold() : .headline)
                Text(verbatim: "\(entry.solved) / \(entry.goal)")
                    .font(compact ? .title3.bold().monospacedDigit() : .title.bold().monospacedDigit())
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                ProgressView(value: Double(min(entry.solved, entry.goal)), total: Double(entry.goal))
                    .tint(.teal)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if family == .systemMedium {
                VStack(spacing: compact ? 2 : 6) {
                    if !compact {
                        Image(systemName: entry.solved >= entry.goal ? "checkmark.seal.fill" : "flag.fill")
                            .font(.title)
                            .foregroundStyle(.teal)
                            .accessibilityHidden(true)
                    }
                    if entry.solved >= entry.goal {
                        Text("Goal reached")
                    }
                    else {
                        Text("Remaining")
                        Text(verbatim: String(entry.goal - entry.solved)).bold()
                    }
                }
                .multilineTextAlignment(.center)
                .font(.subheadline)
                .frame(maxWidth: .infinity)
            }
        }
    }
}

#if DEBUG
    #Preview("Small", as: .systemSmall) {
        PuzzleBoardWidget()
    } timeline: {
        TrainingEntry(date: .now, solved: 12, goal: 20)
    }

    #Preview("Medium", as: .systemMedium) {
        PuzzleBoardWidget()
    } timeline: {
        TrainingEntry(date: .now, solved: 12, goal: 20)
        TrainingEntry(date: .now.addingTimeInterval(3600), solved: 20, goal: 20)
    }
#endif
