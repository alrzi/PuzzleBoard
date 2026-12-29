// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public nonisolated struct SystemSymbol: Hashable, Sendable {
    public static let arrowClockwise = Self("arrow.clockwise")
    public static let arrowDownCircle = Self("arrow.down.circle")
    public static let arrowDownToLine = Self("arrow.down.to.line")
    public static let arrowForward = Self("arrow.forward")
    public static let arrowUp = Self("arrow.up")
    public static let arrowUpRight = Self("arrow.up.right")
    public static let arrowUturnBackward = Self("arrow.uturn.backward")
    public static let arrowUturnBackwardCircle = Self("arrow.uturn.backward.circle")
    public static let arrowUturnForward = Self("arrow.uturn.forward")
    public static let bookmark = Self("bookmark")
    public static let bookmarkFill = Self("bookmark.fill")
    public static let bubbleLeft = Self("bubble.left")
    public static let calendar = Self("calendar")
    public static let checkerboardRectangle = Self("checkerboard.rectangle")
    public static let checkmark = Self("checkmark")
    public static let checkmarkCircle = Self("checkmark.circle")
    public static let checkmarkCircleFill = Self("checkmark.circle.fill")
    public static let checkmarkSealFill = Self("checkmark.seal.fill")
    public static let chevronBackward = Self("chevron.backward")
    public static let chevronDown = Self("chevron.down")
    public static let chevronRight = Self("chevron.right")
    public static let chevronUpChevronDown = Self("chevron.up.chevron.down")
    public static let circleCircleFill = Self("circle.circle.fill")
    public static let cylinderSplit1x2 = Self("cylinder.split.1x2")
    public static let ellipsisBubble = Self("ellipsis.bubble")
    public static let exclamationmarkCircleFill = Self("exclamationmark.circle.fill")
    public static let eyeSlash = Self("eye.slash")
    public static let handTap = Self("hand.tap")
    public static let lightbulb = Self("lightbulb")
    public static let mic = Self("mic")
    public static let paintpalette = Self("paintpalette")
    public static let pauseFill = Self("pause.fill")
    public static let personCircle = Self("person.circle")
    public static let playFill = Self("play.fill")
    public static let skipForward = Self("forward.end")
    public static let sliderHorizontal3 = Self("slider.horizontal.3")
    public static let squareGrid2x2 = Self("square.grid.2x2")
    public static let squareGrid3x3 = Self("square.grid.3x3")
    public static let stopFill = Self("stop.fill")
    public static let xmark = Self("xmark")

    public let rawValue: String

    private init(_ rawValue: String) {
        self.rawValue = rawValue
    }
}
