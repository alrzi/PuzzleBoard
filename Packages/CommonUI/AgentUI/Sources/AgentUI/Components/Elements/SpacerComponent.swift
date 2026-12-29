// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

@Component(name: "spacer", description: "Flexible space between adjacent children of a row or column.")
public struct SpacerComponent: NativeUIComponent {
    @Guide(.minimum(0), .maximum(100))
    public let minimum: Double?

    public var body: some View {
        Spacer(minLength: minimum ?? 0)
    }
}
