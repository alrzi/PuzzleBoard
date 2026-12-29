// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI
import SwiftUI

struct PracticeProgressView: View {
    @Environment(\.boardPalette)
    private var palette

    @Environment(\.isEnabled)
    private var isEnabled

    let viewModel: PracticeProgressModel
    let onRetryTapped: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if viewModel.today != nil {
                Label(
                    viewModel.dailyTitle,
                    systemImage: (viewModel.reachedGoalHere ? SystemSymbol.checkmarkSealFill : .calendar).rawValue,
                )
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(palette.accent)
                .accessibilityIdentifier("practice-daily-goal")
            }
            switch viewModel.status {
            case .idle:
                EmptyView()

            case .saving:
                if isEnabled {
                    ProgressView(.savingProgress)
                }

            case let .failure(failure, isRetrying):
                switch failure {
                case .load, .refreshAfterSolve: Text(.couldntLoadPracticeProgress)
                case .solve: Text(.couldntSaveTheResult)
                case .skip: Text(.couldntSkipThisPuzzleTryChangingItAgain)
                }
                if failure != .skip {
                    PracticeOptionButton(
                        title: .tryAgain,
                        compactTitle: .tryAgain,
                        symbol: .arrowClockwise,
                        isLoading: isRetrying,
                        canTap: !isRetrying,
                        onTapped: onRetryTapped,
                    )
                }
            }
        }
    }
}
