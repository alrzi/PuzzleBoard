// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

public protocol TrainingProgressStore: TrainingPlanHistory, TrainingOverview, TrainingPracticeProgress,
    DailyProgressPublishing {}
