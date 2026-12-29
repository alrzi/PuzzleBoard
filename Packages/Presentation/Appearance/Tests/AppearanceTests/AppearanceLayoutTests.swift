// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import Appearance
import BoardUI
@testable import Domain
import SwiftUI
import Testing

@Suite("Appearance layout")
struct AppearanceLayoutTests {
    @Test(arguments: [ColorScheme.light, .dark], [CGFloat(280), 350])
    func `portrait shows two rows for each palette at phone width`(scheme: ColorScheme, width: CGFloat) throws {
        // Given
        let palette = BoardPalette(theme: .turquoise, accentOverride: .amber)
        let settings = AppearanceSettings(
            theme: .turquoise,
            accent: .amber,
            onThemeSelected: { _ in },
            onAccentSelected: { _ in },
            isCompact: false,
        )
        .environment(\.boardPalette, palette)
        .environment(\.verticalSizeClass, .regular)
        .dynamicTypeSize(.large)
        .padding(20)
        .background(BoardPalette.background)
        .environment(\.colorScheme, scheme)

        // When
        let renderer = ImageRenderer(content: settings)
        renderer.proposedSize = ProposedViewSize(width: width + 40, height: nil)
        let image = try #require(renderer.cgImage)

        // Then
        #expect(image.width == Int(width) + 40)
        #expect(image.height >= 400)
        #expect(image.height <= 510)
        Attachment.record(image, named: "palettes-\(Int(width))-\(scheme).png", as: .png)
    }

    @Test(arguments: ["ru", "en"], [CGFloat(272), 438])
    func `both palettes and automatic accent fit beside the board`(language: String, width: CGFloat) async {
        // Given
        let preferences = StubAppearancePreferences()
        let manager = BoardAppearanceManager(preferences: preferences)
        await manager.set(.accent(.terracotta))
        let model = AppearanceFactory(manager: manager).viewModel()
        let appearance = await manager.lastSelectedAppearance
        let settings = AppearanceSettings(
            theme: appearance.theme,
            accent: appearance.accentOverride,
            onThemeSelected: model.themeSelected,
            onAccentSelected: model.accentSelected,
            isCompact: true,
        )
        .environment(\.locale, Locale(identifier: language))
        .environment(\.verticalSizeClass, .compact)
        .dynamicTypeSize(.large)
        .padding(.vertical, 8)

        // When
        let host = UIHostingController(rootView: settings)
        let size = host.sizeThatFits(in: CGSize(width: width, height: 1000))

        // Then
        #expect(size.height > 0)
        #expect(size.height <= 280)
        #expect(size.width <= width)
    }

    @Test(arguments: DynamicTypeSize.allCases, [true, false])
    func `appearance stays inside the phone viewport`(size: DynamicTypeSize, landscape: Bool) {
        // Given
        let viewport = landscape ? CGSize(width: 568, height: 270) : CGSize(width: 320, height: 540)
        let content = AppearanceContent(
            appearance: BoardAppearance(theme: .forest, accentOverride: nil, playerPieceSet: .classic),
            onThemeSelected: { _ in },
            onAccentSelected: { _ in },
            onPieceSetSelected: { _ in },
        )
        .environment(\.verticalSizeClass, landscape ? .compact : .regular)
        .dynamicTypeSize(size)

        // When
        let host = UIHostingController(rootView: content)
        let pixel = 1 / host.traitCollection.displayScale
        let bounds = host.sizeThatFits(in: viewport)

        // Then
        #expect(bounds.width <= viewport.width + pixel, "Width: \(bounds.width)")
        #expect(bounds.height <= viewport.height)
    }
}
