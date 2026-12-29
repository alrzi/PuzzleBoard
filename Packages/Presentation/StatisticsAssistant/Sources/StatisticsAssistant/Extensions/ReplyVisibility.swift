// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import AgentUI
import Domain

extension Node where Components == ReplyComponent {
    var isTransparent: Bool {
        modifiers.contains { style in
            if case let .opacity(opacity) = style {
                return opacity.value == 0
            }
            return false
        }
    }

    /// At most three periods times two detail states. Each tab can be selected independently.
    func isUsable() throws -> Bool {
        typealias State = ChatActionHandler.State
        let start = State()
        var pending = [start]
        var visited: Set<State> = [start]
        var predecessors = [State: Set<State>]()
        var visible = Set<Set<String>>()
        var required = Set<Set<String>>()
        collectConditions([], into: &required)
        while let state = pending.popLast() {
            var actions = Set<String>()
            guard try inspect(
                state,
                inherited: [],
                required: required,
                actions: &actions,
                visible: &visible,
            )
            else {
                return false
            }
            if required.isEmpty {
                return true
            }
            for action in actions {
                let next = state.applying(action)
                predecessors[next, default: []].insert(state)
                if visited.insert(next).inserted {
                    pending.append(next)
                }
            }
        }
        var returning = Set<State>()
        pending = [start]
        while let state = pending.popLast() {
            if returning.insert(state).inserted {
                pending.append(contentsOf: predecessors[state] ?? [])
            }
        }
        return returning == visited && required.isSubset(of: visible)
    }

    private func conditions(_ inherited: Set<String>) -> Set<String> {
        var flags = inherited
        for case let .when(condition) in modifiers {
            flags.insert(condition.key)
        }
        return flags
    }

    private func collectConditions(_ inherited: Set<String>, into result: inout Set<Set<String>>) {
        let flags = conditions(inherited)
        if !flags.isEmpty {
            result.insert(flags)
        }
        for child in slots.values.joined() {
            child.collectConditions(flags, into: &result)
        }
    }

    private func inspect(
        _ state: ChatActionHandler.State,
        inherited: Set<String>,
        required: Set<Set<String>>,
        actions: inout Set<String>,
        visible: inout Set<Set<String>>,
    ) throws -> Bool {
        guard !isTransparent else {
            return false
        }
        let flags = conditions(inherited)
        let selected = state.selected
        guard flags.isSubset(of: selected) else {
            return false
        }
        var meaningful = slots.isEmpty
        switch component {
        case .spacer, .divider:
            return false

        case .shape:
            meaningful = modifiers.contains { style in
                guard case let .tap(tap) = style else {
                    return false
                }
                let next = state.applying(tap.action).selected
                return required.contains { $0.isSubset(of: selected) != $0.isSubset(of: next) }
            }

        case let .button(button):
            actions.insert(button.action)

        default:
            break
        }
        for child in slots.values.joined() {
            let shown = try child.inspect(
                state,
                inherited: flags,
                required: required,
                actions: &actions,
                visible: &visible,
            )
            if case .tabs = component, !shown {
                throw StatisticsAgentError.invalidReport
            }
            meaningful = meaningful || shown
        }
        if meaningful {
            visible.insert(flags)
            for case let .tap(tap) in modifiers {
                actions.insert(tap.action)
            }
        }
        return meaningful
    }
}
