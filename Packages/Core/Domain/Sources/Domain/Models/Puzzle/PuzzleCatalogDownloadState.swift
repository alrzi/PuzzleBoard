// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public enum PuzzleCatalogDownloadState: Equatable, Sendable {
    case preparing
    case available(bytes: Int64)
    case paused(percent: Int)
    case downloading(percent: Int)
    case pausing(percent: Int)
    case cancelling
    case installing
    case installed
    case insufficientSpace
    case failed
}
