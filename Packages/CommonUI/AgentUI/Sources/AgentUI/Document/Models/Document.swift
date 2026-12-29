// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Foundation

package let documentVersion = 1

/// Immutable tree for rendering a validated response.
public struct Document<Components: NativeComponentSet>: Identifiable, Sendable {
    public static var version: Int {
        documentVersion
    }

    public let id = UUID()
    public let root: Node<Components>
    public let issues: [UIIssue]

    public init(root: Node<Components>, issues: [UIIssue]) {
        self.root = root
        self.issues = issues
    }
}
