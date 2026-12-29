// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

struct PracticeActivity: ViewModifier {
    @Environment(\.scenePhase)
    private var scenePhase

    @Environment(\.isEnabled)
    private var isEnabled

    let isPracticing: Bool
    let onActivityChanged: (Bool) -> Void

    func body(content: Content) -> some View {
        content.onChange(of: scenePhase == .active && isEnabled && isPracticing, initial: true) { _, active in
            onActivityChanged(active)
        }
    }
}
