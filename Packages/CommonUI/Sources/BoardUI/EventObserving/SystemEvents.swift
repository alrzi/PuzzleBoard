// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Combine
import Foundation

struct SystemEvents: EventObserving {
    var calendarDayChanges: AnyPublisher<Void, Never> {
        NotificationCenter.default.publisher(for: .NSCalendarDayChanged)
            .map { _ in () }
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
}
