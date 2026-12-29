// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Combine

protocol EventObserving {
    var calendarDayChanges: AnyPublisher<Void, Never> { get }
}
