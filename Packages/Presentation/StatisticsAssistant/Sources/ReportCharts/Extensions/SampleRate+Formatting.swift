// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import Foundation

extension SampleRate {
    func ratio(in locale: Locale) -> String {
        "\(count.formatted(.number.locale(locale))) / \(total.formatted(.number.locale(locale)))"
    }

    func percent(in locale: Locale) -> String {
        fraction.formatted(.percent.locale(locale).precision(.fractionLength(0...1)))
    }
}
