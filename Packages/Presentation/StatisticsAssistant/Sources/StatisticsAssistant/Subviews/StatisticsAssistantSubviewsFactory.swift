// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import BoardUI

public struct StatisticsAssistantSubviewsFactory {
    private let makeComposerModel: () -> QuestionComposerModel

    public init(makeComposerModel: @escaping () -> QuestionComposerModel) {
        self.makeComposerModel = makeComposerModel
    }

    func makeQuestionComposerModel() -> QuestionComposerModel {
        makeComposerModel()
    }

    func makeStatisticsReportModel() -> StatisticsReportModel {
        StatisticsReportModel()
    }
}
