// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public enum DailyTraining {
    public static let goal = 20

    public static func fraction(solved: Int) -> Double {
        Double(min(max(0, solved), goal)) / Double(goal)
    }
}
