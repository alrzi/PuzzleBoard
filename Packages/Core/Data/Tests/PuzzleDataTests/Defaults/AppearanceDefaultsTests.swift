// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation
import KeyValueStorage
@testable import PuzzleData
import Testing

@Suite("Appearance preferences")
struct AppearanceDefaultsTests {
    @Test
    func `new stores use the forest theme and follow its accent`() {
        // Given
        let store = PreferencesStore.inMemory()

        // When
        let preferences = AppearanceDefaults(store: store)

        // Then
        #expect(preferences.theme == .forest)
        #expect(preferences.accentOverride == nil)
        #expect(preferences.playerPieceSet == .classic)
    }

    @Test
    func `manual and automatic accents survive reopening the suite`() throws {
        // Given
        let domain = PreferencesDomain.suite(UUID().uuidString)
        let store = try PreferencesStore.standard.scoped(to: domain)
        defer { try? store.removeAll() }
        let preferences = AppearanceDefaults(store: store)

        // When
        preferences.setTheme(.cherry)
        preferences.setAccentOverride(.ocean)
        preferences.setPlayerPieceSet(.kungFuPanda)
        let restored = try AppearanceDefaults(store: PreferencesStore.standard.scoped(to: domain))

        // Then
        #expect(restored.theme == .cherry)
        #expect(restored.accentOverride == .ocean)
        #expect(restored.playerPieceSet == .kungFuPanda)

        // When
        restored.setAccentOverride(nil)
        restored.setPlayerPieceSet(.classic)
        let automatic = try AppearanceDefaults(store: PreferencesStore.standard.scoped(to: domain))

        // Then
        #expect(automatic.theme == .cherry)
        #expect(automatic.accentOverride == nil)
        #expect(automatic.playerPieceSet == .classic)
    }

    @Test
    func `unrecognized choices fall back independently`() throws {
        // Given
        let name = UUID().uuidString
        let store = try PreferencesStore.standard.scoped(to: .suite(name))
        defer { try? store.removeAll() }
        let raw = try #require(UserDefaults(suiteName: name))
        let preferences = AppearanceDefaults(store: store)

        // When
        preferences.setAccentOverride(.plum)
        raw.set("unknown", forKey: "appearanceTheme")
        raw.set("unknown", forKey: "appearancePlayerPieceSet")

        // Then
        #expect(preferences.theme == .forest)
        #expect(preferences.accentOverride == .plum)
        #expect(preferences.playerPieceSet == .classic)

        // When
        preferences.setTheme(.terracotta)
        raw.set("unknown", forKey: "appearanceAccent")

        // Then
        #expect(preferences.theme == .terracotta)
        #expect(preferences.accentOverride == nil)
    }
}
