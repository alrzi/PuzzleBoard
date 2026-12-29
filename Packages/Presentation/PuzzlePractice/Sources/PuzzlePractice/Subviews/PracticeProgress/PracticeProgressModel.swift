// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import Domain
import Foundation
import Observation

@Observable
final class PracticeProgressModel {
    private let progress: PracticeProgressOperations
    private let calendar = Calendar.autoupdatingCurrent

    private var didRememberPuzzle = false
    private var didSkip = false
    private var readGeneration = 0
    private var completion: Completion?
    private var goalReachedOn: Date?
    private var writeTask: Task<Void, Never>?

    private(set) var today: Int?
    private(set) var failure: PracticeProgressStatus.Failure?
    private(set) var refreshRequest = 0
    private(set) var isRetryingLoad = false

    var status: PracticeProgressStatus {
        if let failure {
            return .failure(failure, isRetrying: isRetryingLoad || isSaving)
        }
        return isSaving ? .saving : .idle
    }

    var isSaving: Bool {
        writeTask != nil
    }

    var acceptsMoves: Bool {
        didRememberPuzzle && !didSkip && !isSaving
    }

    var canChangePuzzle: Bool {
        acceptsMoves && completion == nil && !isRetryingLoad
    }

    var canLeavePuzzle: Bool {
        !isSaving && completion?.status != .pending
    }

    var reachedGoalHere: Bool {
        goalReachedOn != nil
    }

    var isFreePractice: Bool {
        (today ?? 0) >= DailyTraining.goal
    }

    var dailyTitle: String {
        if reachedGoalHere {
            return String(localized: .dailyGoalReached)
        }
        if isFreePractice {
            return String(localized: .freePractice)
        }
        return String(localized: .dailyProgress(today ?? 0, DailyTraining.goal))
    }

    init(progress: PracticeProgressOperations) {
        self.progress = progress
    }

    func screenDidAppear() async {
        await writeTask?.value
        guard !Task.isCancelled, !didSkip else {
            return
        }
        readGeneration += 1
        let generation = readGeneration
        defer {
            if generation == readGeneration {
                isRetryingLoad = false
            }
        }
        do {
            if !didRememberPuzzle {
                try await progress.start()
                guard !Task.isCancelled, generation == readGeneration else {
                    return
                }
                didRememberPuzzle = true
            }
            let date = Date.now
            let count = try await progress.solvedCount(on: date, calendar: calendar)
            guard !Task.isCancelled, generation == readGeneration else {
                return
            }
            today = count
            if failure == .load {
                failure = nil
            }
            if let goalReachedOn, !calendar.isDate(goalReachedOn, inSameDayAs: date) {
                self.goalReachedOn = nil
            }
        }
        catch {
            if !Task.isCancelled, generation == readGeneration, failure == nil {
                failure = .load
            }
        }
    }

    func dayMayHaveChanged() {
        if didRememberPuzzle {
            refreshRequest += 1
        }
    }

    func retryTapped() {
        guard !isRetryingLoad, !isSaving else {
            return
        }
        if failure == .load {
            isRetryingLoad = true
            refreshRequest += 1
        }
        else if failure == .solve || failure == .refreshAfterSolve {
            saveCompletion()
        }
    }

    func replayStarted() {
        goalReachedOn = nil
    }

    func puzzleCompleted(_ result: TrainingAttemptResult?) {
        guard let result else {
            return
        }
        failure = nil
        completion = Completion(result: result)
        saveCompletion()
    }

    func completionSaved() async -> Bool {
        await writeTask?.value
        return completion == nil
    }

    func skipPuzzle(_ result: TrainingAttemptResult?) async -> Bool {
        guard canChangePuzzle, !Task.isCancelled else {
            return false
        }
        guard let result else {
            didSkip = true
            return true
        }
        readGeneration += 1
        failure = nil
        let task = Task {
            defer { writeTask = nil }
            do {
                try await progress.submit(result: result)
                didSkip = true
            }
            catch {
                failure = .skip
            }
        }
        writeTask = task
        await task.value
        return didSkip
    }

    private func saveCompletion() {
        guard let completion, writeTask == nil else {
            return
        }
        readGeneration += 1
        writeTask = Task {
            defer { writeTask = nil }
            do {
                if completion.status == .pending {
                    let inserted = try await progress.submit(result: completion.result)
                    self.completion?.status = inserted ? .inserted : .alreadyRecorded
                }
                let date = Date.now
                let count = try await progress.solvedCount(on: date, calendar: calendar)
                today = count
                let onCompletionDay = calendar.isDate(completion.result.date, inSameDayAs: date)
                if self.completion?.status == .inserted, count == DailyTraining.goal, onCompletionDay {
                    goalReachedOn = completion.result.date
                }
                self.completion = nil
                failure = nil
            }
            catch {
                failure = self.completion?.status == .pending ? .solve : .refreshAfterSolve
            }
        }
    }
}

private struct Completion {
    enum Status {
        case pending
        case inserted
        case alreadyRecorded
    }

    let result: TrainingAttemptResult
    var status = Status.pending
}

enum PracticeProgressStatus: Equatable {
    enum Failure {
        case load
        case solve
        case refreshAfterSolve
        case skip
    }

    case idle
    case saving
    case failure(Failure, isRetrying: Bool)
}
