// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import SwiftUI

@Component(name: "frame", description: "Set a size in points, or set sizing to expand to fill the width.")
public nonisolated struct FrameModifier: UIModifier {
    public enum Sizing: String, CaseIterable, Generable {
        case fit
        case expand
    }

    @Guide(.minimum(1), .maximum(360))
    public let width: Double?
    @Guide(.minimum(1), .maximum(160))
    public let height: Double?
    public let sizing: Sizing?
    public let alignment: LayerAlignment?

    @MainActor
    public func body(content: Content) -> some View {
        let placement = alignment?.alignment ?? .center
        content.frame(width: width.map { CGFloat($0) }, height: height.map { CGFloat($0) }, alignment: placement)
            .frame(maxWidth: sizing == .expand ? .infinity : nil, alignment: placement)
    }
}
