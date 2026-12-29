// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import SwiftUI

struct SolvedBoardFeedback: ViewModifier {
    @Environment(\.boardPalette)
    private var palette

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion
    @Environment(\.colorScheme)
    private var colorScheme
    @State private var didObserveCompletion = false
    @State private var isVisible = false
    @State private var isDrawn = false

    let isComplete: Bool

    func body(content: Content) -> some View {
        content
            .overlay {
                if isVisible {
                    ZStack {
                        Circle()
                            .fill(palette.accent)
                            .overlay { Circle().strokeBorder(.white.opacity(0.75), lineWidth: 2) }
                            .shadow(color: .black.opacity(0.24), radius: 5, y: 2)
                        Path { path in
                            path.move(to: CGPoint(x: 4, y: 18))
                            path.addLine(to: CGPoint(x: 16, y: 30))
                            path.addLine(to: CGPoint(x: 42, y: 4))
                        }
                        .trim(from: 0, to: isDrawn ? 1 : 0)
                        .stroke(colorScheme == .dark ? .black : .white, style: StrokeStyle(
                            lineWidth: 6, lineCap: .round, lineJoin: .round,
                        ))
                        .frame(width: 46, height: 34)
                    }
                    .frame(width: 78, height: 78)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
                    .transition(.opacity)
                    .onAppear {
                        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.28)) { isDrawn = true }
                    }
                }
            }
            .onChange(of: isComplete) { _, completed in
                didObserveCompletion = completed
                if !completed {
                    isVisible = false
                }
            }
            .task(id: didObserveCompletion) {
                guard didObserveCompletion else {
                    return
                }
                do {
                    try await Task.sleep(for: .milliseconds(220))
                    isDrawn = reduceMotion
                    isVisible = true
                    try await Task.sleep(for: .milliseconds(1100))
                    withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18)) { isVisible = false }
                }
                catch {
                    isVisible = false
                }
            }
    }
}
