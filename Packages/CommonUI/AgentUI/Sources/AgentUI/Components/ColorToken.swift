// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

/// The host defines the accepted JSON values and their SwiftUI colors.
public protocol ColorToken: Generable {
    var color: Color { get }
}
