// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation
import SwiftUI

@Component(
    name: "time",
    description: "Use ISO 8601 date with time and zone or Unix startMs. Require seconds only for countdown (paused at startMs=0). No alarm. Years are full years elapsed.",
)
public struct TimeComponent: NativeUIComponent {
    public enum Style: String, CaseIterable, Generable {
        case date
        case relative
        case years
        case timer
        case countdown
    }

    public let style: Style
    public let date: String?
    @Guide(.minimum(-62_135_596_800_000), .maximum(253_402_300_799_000))
    public let startMs: Int?
    @Guide(.minimum(1), .maximum(315_576_000_000))
    public let seconds: Int?
    @Guide(.minimum(10), .maximum(72))
    public let size: Double?

    public var reference: Date {
        if let date, let parsed = try? Date.ISO8601FormatStyle().parse(date) {
            return parsed
        }
        return Date(timeIntervalSince1970: Double(startMs ?? 0) / 1000)
    }

    public var body: some View {
        Group {
            switch style {
            case .date:
                Text(reference, style: .date)

            case .relative:
                Text(reference, style: .relative)

            case .years:
                Text(
                    Calendar(identifier: .gregorian).dateComponents([.year], from: reference, to: .now).year ?? 0,
                    format: .number,
                )

            case .timer:
                Text(reference, style: .timer)

            case .countdown:
                Text(
                    timerInterval: reference...reference.addingTimeInterval(Double(seconds ?? 0)),
                    pauseTime: startMs == 0 ? reference : nil,
                    countsDown: true,
                )
            }
        }
        .font(.system(size: size ?? 22, weight: .semibold, design: .rounded))
        .monospacedDigit()
        .lineLimit(1)
        .minimumScaleFactor(0.6)
    }

    public init(style: Style, date: String?, startMs: Int?, seconds: Int?, size: Double?) throws(UIIssue) {
        guard (date == nil) != (startMs == nil) else {
            throw UIIssue(path: UIPath(Field.date), reason: .dateSource)
        }
        if let date, (try? Date.ISO8601FormatStyle().parse(date)) == nil {
            throw UIIssue(path: UIPath(Field.date), reason: .dateFormat)
        }
        guard (style == .countdown) == (seconds != nil), seconds.map({ $0 > 0 }) != false else {
            throw UIIssue(path: UIPath(Field.seconds), reason: .countdownDuration)
        }
        self.style = style
        self.date = date
        self.startMs = startMs
        self.seconds = seconds
        self.size = size
    }
}
