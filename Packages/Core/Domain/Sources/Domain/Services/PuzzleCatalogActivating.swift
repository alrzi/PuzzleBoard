// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public protocol PuzzleCatalogActivating: Sendable {
    func restoreInstalledCatalog() async -> Bool
    func activateDownloadedCatalog() async throws
}
