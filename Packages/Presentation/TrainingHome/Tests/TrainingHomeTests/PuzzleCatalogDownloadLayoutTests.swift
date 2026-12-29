// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import SwiftUI
import Testing
@testable import TrainingHome

@Suite("Catalog download layout")
struct PuzzleCatalogDownloadLayoutTests {
    @Test(arguments: DynamicTypeSize.allCases, ["ru", "en"])
    func `progress and controls keep the row stable`(size: DynamicTypeSize, language: String) throws {
        // Given
        let bytes: Int64 = 562_200_000
        let states: [PuzzleCatalogDownloadState] = [
            .available(bytes: bytes), .downloading(percent: 0), .downloading(percent: 43),
            .pausing(percent: 43), .paused(percent: 43), .downloading(percent: 99),
            .installing, .installed, .cancelling, .failed, .insufficientSpace,
        ]
        for width in [CGFloat(288), 343, 408] {
            var heights: Set<Int> = []
            for state in states {
                // When
                let renderer = ImageRenderer(content: PuzzleCatalogDownloadRow(
                    state: state,
                    bytes: bytes,
                    onDownloadTapped: {},
                    onPauseTapped: {},
                    onCancelTapped: {},
                )
                .environment(\.locale, Locale(identifier: language))
                .dynamicTypeSize(size))
                renderer.proposedSize = ProposedViewSize(width: width, height: nil)
                let image = try #require(renderer.cgImage)
                heights.insert(image.height)

                // Then
                #expect(image.width == Int(width))
            }
            #expect(heights.count == 1, "Width \(width), heights \(heights)")
        }
    }

    @Test(arguments: DynamicTypeSize.allCases)
    func `database stays square at every text size`(size: DynamicTypeSize) throws {
        // Given
        let icon = PuzzleCatalogDownloadIcon(progress: 0.43, accent: .blue).dynamicTypeSize(size)

        // When
        let image = try #require(ImageRenderer(content: icon).cgImage)

        // Then
        #expect(image.width == image.height)
        #expect((40...80).contains(image.width))
    }
}
