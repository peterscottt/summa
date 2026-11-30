import Foundation
import SwiftData

// Saved user data. Every property has a default and nothing is marked unique,
// so iCloud sync (CloudKit) can be switched on later without a migration.

@Model
public final class SettingsRecord {
    public var defaultMinutes: Int = 15
    public var startDate: Date?
    public var textSizeStep: Int = 0
    public var reminderOn: Bool = false
    /// Minutes after midnight. 480 is 8:00 AM.
    public var reminderMinuteOfDay: Int = 480
    public var lockOn: Bool = false
    /// The reader's own measured pace. Nil until enough sessions exist.
    public var measuredWordsPerMinute: Double?

    public init() {}
}

@Model
public final class SessionRecord {
    /// `SummaDay.key` of the day this session belongs to. One session per day.
    public var dayKey: String = ""
    public var minutesSet: Int = 0
    public var intention: String = ""
    public var startedAt: Date?
    public var activeSeconds: Double = 0
    public var isDone: Bool = false
    /// The encoded session engine, saved after every step so a closed app resumes in place.
    public var engineState: Data?

    public init() {}
}

/// One per finished article. The source of truth for progress.
@Model
public final class LessonCompletionRecord {
    public var articleID: String = ""
    public var sessionDayKey: String = ""
    public var finishedAt: Date = Date.distantPast
    public var secondsSpent: Double = 0

    public init() {}
}

@Model
public final class QuizAnswerRecord {
    public var questionID: String = ""
    public var questionVersion: Int = 1
    public var chosenIndex: Int = 0
    public var isCorrect: Bool = false
    public var answeredAt: Date = Date.distantPast
    public var isReview: Bool = false

    public init() {}
}

/// A saved place in the Book: a question ("I-II.1") or an article ("I-II.1.2").
@Model
public final class BookmarkRecord {
    public var targetID: String = ""
    public var createdAt: Date = Date.distantPast

    public init() {}
}

// MARK: Plain records
//
// The same saved data as plain Codable structs with no SwiftData. Any store that
// follows `UserStoring` reads and writes these. The @Model classes above go away
// once the app has moved over (FS-04).

public struct ReaderSettings: Codable, Equatable, Sendable {
    public var defaultMinutes: Int = 15
    public var startDate: Date?
    public var textSizeStep: Int = 0
    public var reminderOn: Bool = false
    /// Minutes after midnight. 480 is 8:00 AM.
    public var reminderMinuteOfDay: Int = 480
    public var lockOn: Bool = false
    /// The reader's own measured pace. Nil until enough sessions exist.
    public var measuredWordsPerMinute: Double?

    public init() {}
}

public struct SessionEntry: Codable, Equatable, Sendable {
    /// `SummaDay.key` of the day this session belongs to. One session per day.
    public var dayKey: String = ""
    public var minutesSet: Int = 0
    public var intention: String = ""
    public var startedAt: Date?
    public var activeSeconds: Double = 0
    public var isDone: Bool = false
    /// The encoded session engine, saved after every step so a closed app resumes in place.
    public var engineState: Data?

    public init() {}
}

/// One per finished article. The source of truth for progress.
public struct LessonCompletion: Codable, Equatable, Sendable {
    public var articleID: String = ""
    public var sessionDayKey: String = ""
    public var finishedAt: Date = Date.distantPast
    public var secondsSpent: Double = 0

    public init() {}
}

public struct QuizAnswer: Codable, Equatable, Sendable {
    public var questionID: String = ""
    public var questionVersion: Int = 1
    public var chosenIndex: Int = 0
    public var isCorrect: Bool = false
    public var answeredAt: Date = Date.distantPast
    public var isReview: Bool = false

    public init() {}
}

/// A saved place in the Book: a question ("I-II.1") or an article ("I-II.1.2").
public struct Bookmark: Codable, Equatable, Sendable {
    public var targetID: String = ""
    public var createdAt: Date = Date.distantPast

    public init() {}
}

/// What other readers may one day see about this reader. Never holds the email
/// address, the session intention, quiz answers or bookmarks.
/// Any property added later must be optional, so saved profiles keep matching.
public struct Profile: Codable, Equatable, Sendable {
    /// 1 to 30 characters. Two readers may share a name.
    public var displayName: String = ""
    public var joinedAt: Date = Date.distantPast
    /// The reader's choice to share the two counts below. Starts off.
    public var showsProgress: Bool = false
    /// Saved as 0 while `showsProgress` is false.
    public var streakCount: Int = 0
    /// Saved as 0 while `showsProgress` is false.
    public var articlesFinished: Int = 0

    public init() {}
}
