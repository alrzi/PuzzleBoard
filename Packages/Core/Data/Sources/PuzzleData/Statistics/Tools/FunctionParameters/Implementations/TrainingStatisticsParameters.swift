// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

struct TrainingStatisticsParameters: FunctionParameters {
    enum Game: String, Decodable, CaseIterable {
        case all
        case chess
        case russian
        case international
    }

    enum Grouping: String, Decodable, CaseIterable {
        case total
        case discipline
        case hour
        case day
        case weekday
        case weekdayHour = "weekday_hour"
        case theme
        case ratingBand = "rating_band"
        case events
        case eventTheme = "event_theme"
        case eventDay = "event_day"
        case eventHour = "event_hour"
        case difficulty
        case moveNumber = "move_number"
        case piece
        case thinkingTime = "thinking_time"
        case sessionMinutes = "session_minutes"
        case replay
        case skipMistakes = "skip_mistakes"
        case selection
    }

    enum CodingKeys: String, CodingKey, CaseIterable {
        case discipline
        case grouping
        case start
        case end
    }

    static let name = "read_training_statistics"
    static let schema = FunctionSchema.object(CodingKeys.self) { key in
        switch key {
        case .discipline: .choices(Game.self)
        case .grouping: .choices(Grouping.self)
        case .start, .end: .string
        }
    }

    static let toolDescription = """
    Read aggregate puzzle attempts for a discipline (russian and international are draughts).
    Use ISO 8601 start inclusive and end exclusive with offsets, or empty strings for all history up to now.
    Local hours are 00-23, weekdays 0=Sunday to 6=Saturday. Rating bands have width 100.
    Independent means solved without hints, not necessarily without mistakes. Skips count as attempts.
    Use events for detailed totals, event_theme, event_day, event_hour for detailed breakdowns, difficulty for requested level,
    replay for original vs replay, session_minutes for five-minute bands of active play (bucket = lower bound).
    A session is one visit to the practice screen. Runs include unfinished puzzles and replays.
    For moves use thinking_time (seconds per decision), move_number (player turn) or piece.
    Decisions exclude taps, partial jumps and opponent replies. Error rate = mistakes per decision.
    Use skip_mistakes for skips grouped by prior mistakes, selection for new difficulty and theme choices.
    Detailed data starts when logging was enabled. No rows means no evidence. Event times exclude background,
    options and opponent animation. A hint shows the piece; a reveal shows the path.
    """

    let discipline: Game
    let grouping: Grouping
    let start: String
    let end: String
}
