// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

enum TrainingProgressError: Error {
    case invalidAttemptDate
    case unknownDiscipline(String)
    case unknownTheme(String)
    case unknownOutcome(String)
}
