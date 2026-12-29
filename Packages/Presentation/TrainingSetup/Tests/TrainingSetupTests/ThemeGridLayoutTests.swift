// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import SwiftUI
import Testing
@testable import TrainingSetup

@Suite("Theme board layout")
struct ThemeGridLayoutTests {
    @Test(arguments: DynamicTypeSize.allCases, [true, false])
    func `the theme board fits the available width`(size: DynamicTypeSize, landscape: Bool) async throws {
        // Given
        let width: CGFloat = landscape ? 320 : 288
        let inventory = try await StubSetupManager(counts: nil).inventory(in: .chess)
        let grid = ThemeGrid(
            draft: SeriesDraft(discipline: .chess, previous: nil),
            inventory: inventory,
            onThemeTapped: { _ in },
            onAllTapped: {},
        )
        .environment(\.locale, Locale(identifier: "ru"))
        .environment(\.verticalSizeClass, landscape ? .compact : .regular)
        .dynamicTypeSize(size)
        .fixedSize(horizontal: false, vertical: true)

        // When
        let host = UIHostingController(rootView: grid)
        let pixel = 1 / host.traitCollection.displayScale
        let bounds = host.sizeThatFits(in: CGSize(width: width, height: 4000))

        // Then
        #expect(bounds.width <= width + pixel, "Width: \(bounds.width)")
        #expect(bounds.height >= 3 * 44)
        if landscape, size <= .large {
            #expect(bounds.height <= 290)
        }
    }
}
