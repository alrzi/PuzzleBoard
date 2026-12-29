// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

enum PracticeTestLanguage {
    static var isRussian: Bool {
        Bundle.preferredLocalizations(from: ["en", "ru"], forPreferences: Locale.preferredLanguages).first == "ru"
    }
}
