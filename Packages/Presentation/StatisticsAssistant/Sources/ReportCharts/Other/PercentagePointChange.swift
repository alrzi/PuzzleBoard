// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import Foundation

func percentagePointChange(_ difference: Double, unit: String, locale: Locale) -> String {
    let change = (difference * 100).formatted(.number.locale(locale).precision(.fractionLength(0...1))
        .sign(strategy: .always(includingZero: false)))
    return "\(change) \(unit)"
}
