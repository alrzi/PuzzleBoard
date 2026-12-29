// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import SwiftUI
import UIKit

public extension EnvironmentValues {
    @Entry var boardPalette = BoardPalette(theme: .forest, accentOverride: nil)
}

public nonisolated struct BoardPalette: Sendable {
    private static let forest = adaptive(light: 0x1F5E45, dark: 0x80D1A8)
    private static let ocean = adaptive(light: 0x215DA6, dark: 0x89BDFF)
    private static let plum = adaptive(light: 0x7043A0, dark: 0xC6A2FB)
    private static let cherry = adaptive(light: 0xA43555, dark: 0xFF9FB8)
    private static let terracotta = adaptive(light: 0x96441C, dark: 0xFFB58A)
    private static let turquoise = adaptive(light: 0x006867, dark: 0x62DCD2)
    private static let indigo = adaptive(light: 0x4149A1, dark: 0xA8AFFF)
    private static let graphite = adaptive(light: 0x46505E, dark: 0xC4CDD8)
    private static let walnut = adaptive(light: 0x704C32, dark: 0xE1BC99)
    private static let amber = adaptive(light: 0x805600, dark: 0xFFD05A)

    public static let background = Color(uiColor: .systemGroupedBackground)
    public static let panel = Color(uiColor: .secondarySystemGroupedBackground)
    public static let cardGreen = Color(red: 0.19, green: 0.56, blue: 0.32)
    public static let cardOrange = Color(red: 0.95, green: 0.51, blue: 0.12)
    public static let cardPurple = Color(red: 0.46, green: 0.37, blue: 0.84)
    static let ink = Color(red: 0.09, green: 0.14, blue: 0.13)
    static let ivory = Color(red: 1.00, green: 0.99, blue: 0.93)

    public let accent: Color
    public let lightSquare: Color
    public let darkSquare: Color
    public let hint: Color
    public let hintText: Color

    public init(theme: BoardTheme, accentOverride: BoardTheme?) {
        accent = Self.accent(for: accentOverride ?? theme)
        hintText = Self.accent(for: theme)
        switch theme {
        case .forest:
            lightSquare = Color(red: 0.93, green: 0.91, blue: 0.82)
            darkSquare = Color(red: 0.49, green: 0.60, blue: 0.48)
            hint = Color(red: 1.00, green: 0.76, blue: 0.29)

        case .ocean:
            lightSquare = Color(red: 0.90, green: 0.93, blue: 0.96)
            darkSquare = Color(red: 0.47, green: 0.60, blue: 0.72)
            hint = Color(red: 1.00, green: 0.63, blue: 0.23)

        case .plum:
            lightSquare = Color(red: 0.94, green: 0.91, blue: 0.96)
            darkSquare = Color(red: 0.63, green: 0.54, blue: 0.71)
            hint = Color(red: 0.42, green: 1.00, blue: 0.77)

        case .cherry:
            lightSquare = Color(red: 0.97, green: 0.91, blue: 0.90)
            darkSquare = Color(red: 0.74, green: 0.51, blue: 0.56)
            hint = Color(red: 1.00, green: 0.91, blue: 0.35)

        case .terracotta:
            lightSquare = Color(red: 0.96, green: 0.90, blue: 0.81)
            darkSquare = Color(red: 0.74, green: 0.55, blue: 0.41)
            hint = Color(red: 0.36, green: 0.86, blue: 1.00)

        case .turquoise:
            lightSquare = Color(red: 0.87, green: 0.96, blue: 0.93)
            darkSquare = Color(red: 0.31, green: 0.64, blue: 0.62)
            hint = Color(red: 1.00, green: 0.68, blue: 0.27)

        case .indigo:
            lightSquare = Color(red: 0.91, green: 0.92, blue: 0.99)
            darkSquare = Color(red: 0.51, green: 0.54, blue: 0.77)
            hint = Color(red: 1.00, green: 0.84, blue: 0.31)

        case .graphite:
            lightSquare = Color(red: 0.92, green: 0.93, blue: 0.94)
            darkSquare = Color(red: 0.52, green: 0.56, blue: 0.61)
            hint = Color(red: 0.41, green: 0.95, blue: 0.81)

        case .walnut:
            lightSquare = Color(red: 0.94, green: 0.88, blue: 0.78)
            darkSquare = Color(red: 0.63, green: 0.51, blue: 0.41)
            hint = Color(red: 0.50, green: 0.91, blue: 1.00)

        case .amber:
            lightSquare = Color(red: 0.99, green: 0.95, blue: 0.82)
            darkSquare = Color(red: 0.79, green: 0.62, blue: 0.28)
            hint = Color(red: 0.40, green: 0.72, blue: 1.00)
        }
    }

    private static func accent(for theme: BoardTheme) -> Color {
        switch theme {
        case .forest: forest
        case .ocean: ocean
        case .plum: plum
        case .cherry: cherry
        case .terracotta: terracotta
        case .turquoise: turquoise
        case .indigo: indigo
        case .graphite: graphite
        case .walnut: walnut
        case .amber: amber
        }
    }

    private static func adaptive(light: Int, dark: Int) -> Color {
        Color(uiColor: UIColor { traits in
            let isDark = traits.userInterfaceStyle == .dark
            let rgb = isDark ? dark : light
            let contrast: CGFloat = traits.accessibilityContrast == .high ? 0.25 : 0.0
            func channel(_ shift: Int) -> CGFloat {
                let value = CGFloat((rgb >> shift) & 0xFF) / 255
                return value * (1 - contrast) + (isDark ? contrast : 0)
            }
            return UIColor(red: channel(16), green: channel(8), blue: channel(0), alpha: 1)
        })
    }
}
