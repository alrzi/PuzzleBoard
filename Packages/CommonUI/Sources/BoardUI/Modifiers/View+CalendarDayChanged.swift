// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

public extension View {
    func onCalendarDayChanged(perform action: @escaping @MainActor () -> Void) -> some View {
        modifier(CalendarDayChanged(events: SystemEvents(), action: action))
    }
}

private struct CalendarDayChanged: ViewModifier {
    let events: any EventObserving
    let action: @MainActor () -> Void

    func body(content: Content) -> some View {
        content.onReceive(events.calendarDayChanges) { action() }
    }
}
