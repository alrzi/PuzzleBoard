// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

import GRDB

struct TrainingEventStatisticsQuery: StatisticsQuery {
    struct Bucket: Codable, FetchableRecord {
        enum CodingKeys: String, CodingKey, CaseIterable {
            case bucket
            case sessions
            case runs
            case starts
            case replays
            case decisions
            case mistakes
            case errorPercent
            case meanThinkingSeconds
            case meanSolveSeconds
            case hints
            case reveals
            case historySteps
            case selections
            case pauses
            case resumes
            case exits
            case solved
            case independent
            case skipped
        }

        let bucket: String
        let sessions: Int
        let runs: Int
        let starts: Int
        let replays: Int
        let decisions: Int
        let mistakes: Int
        let errorPercent: Double?
        let meanThinkingSeconds: Double?
        let meanSolveSeconds: Double?
        let hints: Int
        let reveals: Int
        let historySteps: Int
        let selections: Int
        let pauses: Int
        let resumes: Int
        let exits: Int
        let solved: Int
        let independent: Int
        let skipped: Int
    }

    let grouping: SQL

    func groupedStatistics(for filter: StatisticsFilter) -> SQL {
        """
        WITH events AS (
            SELECT \(literal: grouping) AS category, session_id, run_id, kind, is_replay,
                   thinking_seconds, active_seconds, outcome
            FROM training_event JOIN training_run ON training_run.id = training_event.run_id
            WHERE \(literal: filter.predicate)
        )
        SELECT CAST(category AS TEXT) AS bucket,
               COUNT(DISTINCT session_id) AS sessions, COUNT(DISTINCT run_id) AS runs,
               SUM(kind = 'started') AS starts, SUM(kind = 'started' AND is_replay) AS replays,
               COUNT(thinking_seconds) AS decisions, SUM(kind = 'mistake') AS mistakes,
               ROUND(100.0 * SUM(kind = 'mistake') / NULLIF(COUNT(thinking_seconds), 0), 1) AS errorPercent,
               ROUND(AVG(thinking_seconds), 2) AS meanThinkingSeconds,
               ROUND(AVG(CASE WHEN kind = 'solved' THEN active_seconds END), 2) AS meanSolveSeconds,
               SUM(kind = 'hint') AS hints, SUM(kind = 'reveal') AS reveals,
               SUM(kind IN ('backward', 'forward')) AS historySteps, SUM(kind = 'selection') AS selections,
               SUM(kind = 'paused') AS pauses, SUM(kind = 'resumed') AS resumes, SUM(kind = 'exited') AS exits,
               SUM(kind = 'solved') AS solved, COUNT(CASE WHEN outcome = 'independent' THEN 1 END) AS independent,
               SUM(kind = 'skipped') AS skipped
        FROM events WHERE category IS NOT NULL
        GROUP BY category ORDER BY category
        """
    }
}
