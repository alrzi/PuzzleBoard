// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import SwiftUI

public struct AppearanceFactory {
    private let manager: any BoardAppearanceManaging
    private let writer: AppearanceSelectionWriter

    public init(manager: any BoardAppearanceManaging) {
        self.manager = manager
        writer = AppearanceSelectionWriter(manager: manager)
    }

    public func viewModel() -> AppearanceViewModel {
        AppearanceViewModel(manager: manager, writer: writer)
    }

    public static func view(
        viewModel: AppearanceViewModel,
        onDoneTapped: @escaping () -> Void,
    ) -> some View {
        AppearanceView(viewModel: viewModel) { event in
            switch event {
            case .doneTapped: onDoneTapped()
            }
        }
    }
}
