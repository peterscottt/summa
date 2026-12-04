import Foundation

/// The list of functions any store of the reader's saved data must have.
/// `LocalUserStore` follows it for tests and previews; the app's Firestore store
/// follows it for real accounts. Every function is `async throws` because the
/// Firestore one talks to the network.
///
/// Records are structs, so changing one does not change what is saved.
/// Read it, change the copy, then hand it back with the matching save function.
@MainActor
public protocol UserStoring: AnyObject {
    /// Deletes everything the reader has saved, the profile included.
    func eraseAll() async throws

    // MARK: Settings

    /// The reader's settings. Starting values if nothing has been saved yet.
    func settings() async throws -> ReaderSettings
    func saveSettings(_ settings: ReaderSettings) async throws

    // MARK: Sessions

    func existingSession(for day: SummaDay) async throws -> SessionEntry?
    /// The session for a day, created and saved on first use.
    func session(for day: SummaDay) async throws -> SessionEntry
    /// Saves a session, replacing the one already saved for the same `dayKey`.
    func saveSession(_ session: SessionEntry) async throws
    /// Days whose session was finished.
    func doneDays() async throws -> Set<SummaDay>

    // MARK: Progress

    func recordCompletion(
        articleID: String,
        day: SummaDay,
        finishedAt: Date,
        secondsSpent: Double
    ) async throws
    /// Every article the reader has finished as a lesson.
    func finishedArticleIDs() async throws -> Set<String>

    // MARK: Quiz answers

    func recordAnswer(
        questionID: String,
        version: Int,
        chosenIndex: Int,
        isCorrect: Bool,
        isReview: Bool,
        at date: Date
    ) async throws
    /// All answers, oldest first.
    func answers() async throws -> [QuizAnswer]

    // MARK: Bookmarks

    /// Bookmarked question and article ids, newest first.
    func bookmarkIDs() async throws -> [String]
    /// Adds the bookmark if it is missing, removes it if it is there. Returns the new state.
    @discardableResult
    func toggleBookmark(_ id: String, at date: Date) async throws -> Bool

    // MARK: Profile

    /// The reader's profile. Nil until one has been saved.
    func profile() async throws -> Profile?
    func saveProfile(_ profile: Profile) async throws
}

extension UserStoring {
    /// All answers in the plain form the review queue reads.
    public func answerSummaries() async throws -> [AnswerSummary] {
        return try await answers().map {
            AnswerSummary(
                questionID: $0.questionID,
                isCorrect: $0.isCorrect,
                isReview: $0.isReview,
                answeredAt: $0.answeredAt
            )
        }
    }

    public func isBookmarked(_ id: String) async throws -> Bool {
        return try await bookmarkIDs().contains(id)
    }
}
