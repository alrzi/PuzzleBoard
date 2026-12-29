// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
@testable import PuzzleBoard
import Testing

struct StartupTests {
    @Test
    func `the app assembles the initial practice route and catalog downloads`() {
        // Given
        var downloads: (any PuzzleCatalogDownloading)?

        // When
        let flow = CompositionRoot.start { downloads = $0 }

        // Then
        #expect(downloads != nil)
        #expect(flow.currentRouteModel != nil)
    }
}
