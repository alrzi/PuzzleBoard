// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

extension StatisticsAssistantViewModel {
    enum AccountAction {
        case restore
        case signIn
        case signOut
    }

    enum State {
        case working(AccountAction)
        case signedOut(LocalizedStringResource?)
        case browser(URL)
        case review(LocalizedStringResource?)

        var work: AccountAction? {
            switch self {
            case let .working(work): work
            case .browser: .signIn
            default: nil
            }
        }
    }
}
