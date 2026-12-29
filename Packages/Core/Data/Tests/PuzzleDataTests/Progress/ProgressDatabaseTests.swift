// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation
@testable import PuzzleData
import Testing

struct ProgressDatabaseTests {
    @Test
    func `concurrent requests share one migrated database`() async throws {
        // Given
        let storage = BootstrapStorage()
        try storage.prepare()
        defer { try? storage.cleanUp() }
        let database = ProgressDatabase(storage: storage, logger: DataLoggerSpy())

        // When
        let identities = try await withThrowingTaskGroup(of: ObjectIdentifier.self) { group in
            for _ in 0..<32 {
                group.addTask {
                    try await ObjectIdentifier(database.connection() as AnyObject)
                }
            }
            var values = Set<ObjectIdentifier>()
            for try await identity in group {
                values.insert(identity)
            }
            return values
        }

        // Then
        #expect(identities.count == 1)
    }
}
