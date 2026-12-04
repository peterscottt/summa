import Foundation

// The reader's saved data as plain Codable structs. Any store that follows
// `UserStoring` reads and writes these. Every property has a starting value.

struct ReaderSettings: Codable, Equatable, Sendable {
    var defaultMinutes: Int = 15
    var startDate: Date?
    var textSizeStep: Int = 0
    var reminderOn: Bool = false
    /// Minutes after midnight. 480 is 8:00 AM.
    var reminderMinuteOfDay: Int = 480

    init() {}
}

struct SessionEntry: Codable, Equatable, Sendable {
    /// `SummaDay.key` of the day this session belongs to. One session per day.
    var dayKey: String = ""
    var minutesSet: Int = 0
    var intention: String = ""
    var startedAt: Date?
    var activeSeconds: Double = 0
    var isDone: Bool = false
    /// The encoded session engine, saved after every step so a closed app resumes in place.
    var engineState: Data?

    init() {}
}

/// One per finished article. The source of truth for progress.
struct LessonCompletion: Codable, Equatable, Sendable {
    var articleID: String = ""
    var sessionDayKey: String = ""
    var finishedAt: Date = Date.distantPast
    var secondsSpent: Double = 0

    init() {}
}

struct QuizAnswer: Codable, Equatable, Sendable {
    var questionID: String = ""
    var questionVersion: Int = 1
    var chosenIndex: Int = 0
    var isCorrect: Bool = false
    var answeredAt: Date = Date.distantPast
    var isReview: Bool = false

    init() {}
}

/// A saved place in the Book: a question ("I-II.1") or an article ("I-II.1.2").
struct Bookmark: Codable, Equatable, Sendable {
    var targetID: String = ""
    var createdAt: Date = Date.distantPast

    init() {}
}

/// What other readers may one day see about this reader. Never holds the email
/// address, the session intention, quiz answers or bookmarks.
/// Any property added later must be optional, so saved profiles keep matching.
struct Profile: Codable, Equatable, Sendable {
    /// 1 to 30 characters. Two readers may share a name.
    var displayName: String = ""
    var joinedAt: Date = Date.distantPast
    /// The reader's choice to share the two counts below. Starts off.
    var showsProgress: Bool = false
    /// Saved as 0 while `showsProgress` is false.
    var streakCount: Int = 0
    /// Saved as 0 while `showsProgress` is false.
    var articlesFinished: Int = 0

    init() {}
}
