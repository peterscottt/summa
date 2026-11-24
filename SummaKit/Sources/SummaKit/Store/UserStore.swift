import Foundation
import SwiftData

/// Reads and writes the reader's saved data. Lives on the main actor.
@MainActor
public final class UserStore {
    public static let schema = Schema([
        SettingsRecord.self,
        SessionRecord.self,
        LessonCompletionRecord.self,
        QuizAnswerRecord.self,
        BookmarkRecord.self,
    ])

    public let container: ModelContainer

    private var context: ModelContext { container.mainContext }

    public init(inMemory: Bool = false) throws {
        let configuration = ModelConfiguration(
            schema: Self.schema,
            isStoredInMemoryOnly: inMemory,
            cloudKitDatabase: .none
        )
        container = try ModelContainer(for: Self.schema, configurations: [configuration])
    }

    public func save() throws {
        try context.save()
    }

    /// Deletes everything the reader has saved. Used by tests and by a future "start over".
    public func eraseAll() throws {
        try context.delete(model: SettingsRecord.self)
        try context.delete(model: SessionRecord.self)
        try context.delete(model: LessonCompletionRecord.self)
        try context.delete(model: QuizAnswerRecord.self)
        try context.delete(model: BookmarkRecord.self)
        try context.save()
    }

    // MARK: Settings

    /// The single settings record, created on first use.
    public func settings() throws -> SettingsRecord {
        var descriptor = FetchDescriptor<SettingsRecord>()
        descriptor.fetchLimit = 1
        if let existing = try context.fetch(descriptor).first {
            return existing
        }
        let created = SettingsRecord()
        context.insert(created)
        try context.save()
        return created
    }

    // MARK: Sessions

    public func existingSession(for day: SummaDay) throws -> SessionRecord? {
        let key = day.key
        var descriptor = FetchDescriptor<SessionRecord>(
            predicate: #Predicate<SessionRecord> { $0.dayKey == key }
        )
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }

    /// The session for a day, created on first use.
    public func session(for day: SummaDay) throws -> SessionRecord {
        if let existing = try existingSession(for: day) {
            return existing
        }
        let created = SessionRecord()
        created.dayKey = day.key
        context.insert(created)
        try context.save()
        return created
    }

    // MARK: Progress

    public func recordCompletion(
        articleID: String,
        day: SummaDay,
        finishedAt: Date,
        secondsSpent: Double
    ) throws {
        let record = LessonCompletionRecord()
        record.articleID = articleID
        record.sessionDayKey = day.key
        record.finishedAt = finishedAt
        record.secondsSpent = secondsSpent
        context.insert(record)
        try context.save()
    }

    /// Every article the reader has finished as a lesson.
    public func finishedArticleIDs() throws -> Set<String> {
        Set(try context.fetch(FetchDescriptor<LessonCompletionRecord>()).map(\.articleID))
    }

    // MARK: Quiz answers

    public func recordAnswer(
        questionID: String,
        version: Int,
        chosenIndex: Int,
        isCorrect: Bool,
        isReview: Bool,
        at date: Date
    ) throws {
        let record = QuizAnswerRecord()
        record.questionID = questionID
        record.questionVersion = version
        record.chosenIndex = chosenIndex
        record.isCorrect = isCorrect
        record.isReview = isReview
        record.answeredAt = date
        context.insert(record)
        try context.save()
    }

    /// All answers, oldest first.
    public func answers() throws -> [QuizAnswerRecord] {
        try context.fetch(
            FetchDescriptor<QuizAnswerRecord>(sortBy: [SortDescriptor(\.answeredAt)])
        )
    }

    /// All answers in the plain form the review queue reads.
    public func answerSummaries() throws -> [AnswerSummary] {
        try answers().map {
            AnswerSummary(
                questionID: $0.questionID,
                isCorrect: $0.isCorrect,
                isReview: $0.isReview,
                answeredAt: $0.answeredAt
            )
        }
    }

    // MARK: Bookmarks

    /// Bookmarked question and article ids, newest first.
    public func bookmarkIDs() throws -> [String] {
        try context.fetch(
            FetchDescriptor<BookmarkRecord>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        ).map(\.targetID)
    }

    public func isBookmarked(_ id: String) throws -> Bool {
        try bookmark(id) != nil
    }

    /// Adds the bookmark if it is missing, removes it if it is there. Returns the new state.
    @discardableResult
    public func toggleBookmark(_ id: String, at date: Date) throws -> Bool {
        if let existing = try bookmark(id) {
            context.delete(existing)
            try context.save()
            return false
        }
        let record = BookmarkRecord()
        record.targetID = id
        record.createdAt = date
        context.insert(record)
        try context.save()
        return true
    }

    private func bookmark(_ id: String) throws -> BookmarkRecord? {
        var descriptor = FetchDescriptor<BookmarkRecord>(
            predicate: #Predicate<BookmarkRecord> { $0.targetID == id }
        )
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }

    // MARK: Streak

    /// Days whose session was finished.
    public func doneDays() throws -> Set<SummaDay> {
        let records = try context.fetch(
            FetchDescriptor<SessionRecord>(predicate: #Predicate<SessionRecord> { $0.isDone })
        )
        return Set(records.compactMap { SummaDay(key: $0.dayKey) })
    }
}
