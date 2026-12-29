// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import ReportCharts
import SwiftUI

@Observable
final class ChatActionHandler {
    private enum Action: String, CaseIterable {
        case details
        case day = "period.day"
        case week = "period.week"
        case month = "period.month"
    }

    struct State: Hashable {
        private var period = Action.week
        private var showsDetails = false

        var selected: Set<String> {
            showsDetails ? [period.rawValue, Action.details.rawValue] : [period.rawValue]
        }

        func applying(_ name: String) -> Self {
            guard let action = Action(rawValue: name) else {
                return self
            }
            var next = self
            switch action {
            case .details: next.showsDetails.toggle()
            case .day, .week, .month: next.period = action
            }
            return next
        }
    }

    static let names = Set(Action.allCases.map(\.rawValue))

    private var state = State()

    var selected: Set<String> {
        state.selected
    }

    var controls: AgentActions {
        AgentActions.local(selected: selected, allowed: Self.names) { [weak self] name in
            self?.perform(name)
        }
    }

    func perform(_ name: String) {
        state = state.applying(name)
    }
}
