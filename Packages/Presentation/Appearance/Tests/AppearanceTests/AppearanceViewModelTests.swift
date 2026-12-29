// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@testable import Appearance
import BoardUI
@testable import Domain
import Observation
import Testing

@Suite("Appearance selection", .timeLimit(.minutes(1)))
struct AppearanceViewModelTests {
    @Test(arguments: PlayerPieceSet.allCases)
    func `two subscribers receive selections in tap order and a late subscriber receives the latest`(
        pieceSet: PlayerPieceSet,
    ) async {
        // Given
        let preferences = StubAppearancePreferences()
        let manager: any BoardAppearanceManaging = BoardAppearanceManager(preferences: preferences)
        let factory = AppearanceFactory(manager: manager)
        var first = manager.appearanceSequence.makeAsyncIterator()
        var second = manager.appearanceSequence.makeAsyncIterator()
        let initial = await manager.lastSelectedAppearance
        #expect(await first.next(isolation: #isolation) == initial)
        #expect(await second.next(isolation: #isolation) == initial)

        // When
        do {
            let model = factory.viewModel()
            model.pieceSetSelected(pieceSet)
            model.themeSelected(.plum)
        }
        let reopenedModel = factory.viewModel()
        reopenedModel.themeSelected(.cherry)

        // Then
        let pieces = BoardAppearance(theme: .forest, accentOverride: nil, playerPieceSet: pieceSet)
        let plum = BoardAppearance(theme: .plum, accentOverride: nil, playerPieceSet: pieceSet)
        let themed = BoardAppearance(theme: .cherry, accentOverride: nil, playerPieceSet: pieceSet)
        #expect(await first.next(isolation: #isolation) == pieces)
        #expect(await first.next(isolation: #isolation) == plum)
        #expect(await first.next(isolation: #isolation) == themed)
        #expect(await second.next(isolation: #isolation) == pieces)
        #expect(await second.next(isolation: #isolation) == plum)
        #expect(await second.next(isolation: #isolation) == themed)
        var late = manager.appearanceSequence.makeAsyncIterator()
        #expect(await late.next(isolation: #isolation) == themed)
        #expect(await manager.lastSelectedAppearance == themed)

        // When
        reopenedModel.pieceSetSelected(.classic)

        // Then
        #expect(await late.next(isolation: #isolation)?.playerPieceSet == .classic)
        let reopened = BoardAppearanceManager(preferences: preferences)
        #expect(await reopened.lastSelectedAppearance == BoardAppearance(
            theme: .cherry,
            accentOverride: nil,
            playerPieceSet: .classic,
        ))
    }

    @Test
    func `the model observes the selection and a new manager restores it`() async {
        // Given
        let preferences = StubAppearancePreferences()
        let manager = BoardAppearanceManager(preferences: preferences)
        let model = AppearanceFactory(manager: manager).viewModel()
        let observation = Task { await model.screenLoadTaskStarted() }
        defer { observation.cancel() }

        // When
        await manager.set(.theme(.plum))
        await manager.set(.accent(.cherry))
        let restored = BoardAppearanceManager(preferences: preferences)

        // Then
        let expected = BoardAppearance(theme: .plum, accentOverride: .cherry, playerPieceSet: .classic)
        let updates = Observations { model.appearance }
        let displayed = await updates.first { @Sendable in $0 == expected }
        #expect(displayed == expected)
        #expect(await restored.lastSelectedAppearance == expected)
    }

    @Test(arguments: BoardTheme.allCases)
    func `only the board theme determines squares and hints`(theme: BoardTheme) async throws {
        // Given
        let preferences = StubAppearancePreferences()
        let manager: any BoardAppearanceManaging = BoardAppearanceManager(preferences: preferences)
        let model = AppearanceFactory(manager: manager).viewModel()
        let original = BoardPalette(theme: theme, accentOverride: nil)
        var updates = manager.appearanceSequence.makeAsyncIterator()
        _ = await updates.next(isolation: #isolation)

        // When
        model.themeSelected(theme)

        // Then
        #expect(await updates.next(isolation: #isolation)?.theme == theme)
        for accent in BoardTheme.allCases {
            // When
            model.accentSelected(accent)

            // Then
            let selection = try #require(await updates.next(isolation: #isolation))
            let palette = BoardPalette(theme: selection.theme, accentOverride: selection.accentOverride)
            #expect(palette.accent == BoardPalette(theme: accent, accentOverride: nil).accent)
            #expect(palette.lightSquare == original.lightSquare)
            #expect(palette.darkSquare == original.darkSquare)
            #expect(palette.hint == original.hint)
            #expect(palette.hintText == original.hintText)
        }
    }

    @Test
    func `an explicit matching accent stays fixed until automatic is selected`() async {
        // Given
        let preferences = StubAppearancePreferences()
        let manager: any BoardAppearanceManaging = BoardAppearanceManager(preferences: preferences)
        await manager.set(.theme(.cherry))
        await manager.set(.accent(.cherry))

        // When
        await manager.set(.theme(.forest))
        let restored = BoardAppearanceManager(preferences: preferences)

        // Then
        #expect(await restored.lastSelectedAppearance.theme == .forest)
        #expect(await restored.lastSelectedAppearance.accentOverride == .cherry)

        // When
        await restored.set(.accent(nil))
        await restored.set(.theme(.ocean))

        // Then
        #expect(await restored.lastSelectedAppearance == BoardAppearance(
            theme: .ocean,
            accentOverride: nil,
            playerPieceSet: .classic,
        ))
    }
}
