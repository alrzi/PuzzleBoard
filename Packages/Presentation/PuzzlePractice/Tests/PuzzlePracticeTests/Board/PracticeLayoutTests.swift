// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import PuzzlePractice
import SwiftUI
import Testing

struct PracticeLayoutTests {
    @Test
    func `portrait content reserves full height for long feedback and buttons`() async throws {
        // Given
        let model = try await loadPractice(
            puzzle: PracticePuzzles.rookCapture,
            progress: RecordingPracticeProgress(solvedToday: 0),
        )
        let layout = PracticeLayout(
            board: model.board,
            controls: model.screen.controls,
            run: nil,
            usesSideNavigation: false,
            typeSize: .large,
        )

        // When
        let regular = pageHeight(layout, buttonHeight: 44, detailsHeight: 400, viewport: nil)
        let large = pageHeight(layout, buttonHeight: 88, detailsHeight: 400, viewport: nil)

        // Then
        #expect(regular >= 404 + 400 + 44)
        #expect(abs(large - regular - 44) < 1)
    }

    @Test
    func `short portrait content fills available height above buttons`() async throws {
        // Given
        let model = try await loadPractice(
            puzzle: PracticePuzzles.rookCapture,
            progress: RecordingPracticeProgress(solvedToday: 0),
        )
        let layout = PracticeLayout(
            board: model.board,
            controls: model.screen.controls,
            run: nil,
            usesSideNavigation: false,
            typeSize: .large,
        )

        // When
        let height = pageHeight(layout, buttonHeight: 44, detailsHeight: 40, viewport: 850)

        // Then
        #expect(abs(height - 850) < 1)
    }

    private func pageHeight(
        _ layout: PracticeLayout,
        buttonHeight: CGFloat,
        detailsHeight: CGFloat,
        viewport: CGFloat?,
    ) -> CGFloat {
        let content = PracticePageView(layout: layout) {
            Color.clear.aspectRatio(1, contentMode: .fit)
        } details: {
            Color.clear.frame(height: detailsHeight)
        } actions: {
            Color.clear.frame(height: buttonHeight)
        }
        let page = content.dynamicTypeSize(.large)
            .fixedSize(horizontal: false, vertical: viewport == nil)
        let host = UIHostingController(rootView: page)
        return host.sizeThatFits(in: CGSize(width: 428, height: viewport ?? 2000)).height
    }
}
