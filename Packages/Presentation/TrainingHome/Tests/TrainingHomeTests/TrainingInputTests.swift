// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
@testable import Domain
import SwiftUI
import Testing
@testable import TrainingHome
import UIKit

@Suite("Training screen assistant input")
struct TrainingInputTests {
    @Test(arguments: ["ru", "en"])
    func `composer fits a narrow training screen`(language: String) {
        // Given
        let input = HomeComposer(onChatTapped: {}, onInputTapped: {}, onVoiceTapped: {})

        // When
        let host = UIHostingController(rootView: input
            .dynamicTypeSize(.large)
            .environment(\.locale, Locale(identifier: language)))
        let size = host.sizeThatFits(in: CGSize(width: 288, height: 640))

        // Then
        #expect(size.width == 288)
        #expect((58...72).contains(size.height))
    }

    @Test(arguments: DynamicTypeSize.allCases, ["ru", "en"])
    func `input fits a narrow phone across text sizes`(size: DynamicTypeSize, language: String) {
        // Given
        let input = HomeComposer(onChatTapped: {}, onInputTapped: {}, onVoiceTapped: {})
            .environment(\.locale, Locale(identifier: language))
            .dynamicTypeSize(size)

        // When
        let bounds = UIHostingController(rootView: input).sizeThatFits(in: CGSize(width: 288, height: 640))

        // Then
        #expect(bounds.width <= 288)
        #expect(bounds.height >= 44)
        #expect(bounds.height < 160)
    }

    @Test(arguments: [false, true], [DynamicTypeSize.large, .accessibility5])
    func `loading fills the viewport above the composer`(landscape: Bool, size: DynamicTypeSize) {
        // Given
        let viewport = landscape ? CGSize(width: 760, height: 350) : CGSize(width: 375, height: 620)
        let catalog = StubPuzzleCatalog(available: [:])
        let model = TrainingHomeFactory(
            logger: TestLogger(),
            dashboard: TrainingDashboardLoader(puzzleCatalog: catalog, progress: StubTrainingOverview(today: [:])),
            subviewsFactory: TrainingHomeSubviewsFactory(logger: TestLogger(), downloads: catalog),
        ).viewModel()
        let screen = TrainingHomeView(viewModel: model) { _ in }
            .environment(\.locale, Locale(identifier: "ru"))
            .environment(\.verticalSizeClass, landscape ? .compact : .regular)
            .dynamicTypeSize(size)

        // When
        let host = UIHostingController(rootView: screen)
        let bounds = host.sizeThatFits(in: viewport)

        // Then
        #expect(bounds == viewport)
    }
}
