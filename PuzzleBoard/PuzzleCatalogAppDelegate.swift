// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import UIKit

final class PuzzleCatalogAppDelegate: NSObject, UIApplicationDelegate {
    var downloads: (any PuzzleCatalogDownloading)?

    func application(
        _: UIApplication,
        handleEventsForBackgroundURLSession identifier: String,
        completionHandler: @escaping () -> Void,
    ) {
        guard let downloads else {
            completionHandler()
            return
        }
        let finish: @MainActor @Sendable () -> Void = { completionHandler() }
        Task {
            await downloads.handleBackgroundEvents(identifier: identifier) {
                DispatchQueue.main.async(execute: finish)
            }
        }
    }
}
