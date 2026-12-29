// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

@main
struct PuzzleBoardApp: App {
    @UIApplicationDelegateAdaptor(PuzzleCatalogAppDelegate.self)
    private var appDelegate
    @State private var flow: AppFlow

    var body: some Scene {
        WindowGroup {
            AppFlowContainer(flow: flow)
        }
    }

    init() {
        let delegate = _appDelegate.wrappedValue
        _flow = State(initialValue: CompositionRoot.start { delegate.downloads = $0 })
    }
}
