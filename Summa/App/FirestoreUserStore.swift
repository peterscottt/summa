import FirebaseFirestore
import Foundation
import SummaKit

/// The real store: the reader's saved data in Cloud Firestore, under their own id.
/// It has the same functions as `LocalUserStore`, so `AppModel` cannot tell them apart.
///
/// Layout (docs/firestore-prd.md, 5.2):
///   users/{uid}                      the settings
///   users/{uid}/sessions/{dayKey}    one session per Summa day
///   users/{uid}/completions/{auto}   one per finished article
///   users/{uid}/answers/{auto}       one per quiz answer
///   users/{uid}/bookmarks/{targetID} one per bookmark
///   profiles/{uid}                   the public profile
@MainActor
final class FirestoreUserStore: UserStoring {
    /// A Firestore document cannot be larger than 1 MB. Warn long before that.
    static let engineStateWarningBytes = 500_000

    /// The reader's Firebase Auth id. Every path below starts from it.
    private let uid: String

    init(uid: String) {
        self.uid = uid
    }

    // MARK: Places in the database

    /// The reader's own document. It holds their settings.
    private var userDocument: DocumentReference {
        return Firestore.firestore().collection("users").document(uid)
    }

    /// One session per Summa day, named by the day key.
    private var sessions: CollectionReference {
        return userDocument.collection("sessions")
    }

    /// One document per finished article.
    private var completions: CollectionReference {
        return userDocument.collection("completions")
    }

    /// One document per quiz answer.
    private var answersCollection: CollectionReference {
        return userDocument.collection("answers")
    }

    /// One document per bookmark, named by the bookmarked id.
    private var bookmarks: CollectionReference {
        return userDocument.collection("bookmarks")
    }

    /// The public profile.
    private var profileDocument: DocumentReference {
        return Firestore.firestore().collection("profiles").document(uid)
    }

    // MARK: Erase

    /// Deletes every document in one collection.
    private func deleteAll(in collection: CollectionReference) async throws {
        let snapshot = try await collection.getDocuments()
        for document in snapshot.documents {
            try await document.reference.delete()
        }
    }

    func eraseAll() async throws {
        // Deleting a document does not delete the collections inside it,
        // so each one is emptied first.
        try await deleteAll(in: sessions)
        try await deleteAll(in: completions)
        try await deleteAll(in: answersCollection)
        try await deleteAll(in: bookmarks)
        try await profileDocument.delete()
        try await userDocument.delete()
    }

    // MARK: Settings

    func settings() async throws -> ReaderSettings {
        let snapshot = try await userDocument.getDocument()
        guard snapshot.exists else {
            return ReaderSettings()
        }
        return try snapshot.data(as: ReaderSettings.self)
    }

    func saveSettings(_ settings: ReaderSettings) async throws {
        let data = try Firestore.Encoder().encode(settings)
        try await userDocument.setData(data)
    }

    // MARK: Sessions

    func existingSession(for day: SummaDay) async throws -> SessionEntry? {
        let snapshot = try await sessions.document(day.key).getDocument()
        guard snapshot.exists else {
            return nil
        }
        return try snapshot.data(as: SessionEntry.self)
    }

    func session(for day: SummaDay) async throws -> SessionEntry {
        if let existing = try await existingSession(for: day) {
            return existing
        }
        var made = SessionEntry()
        made.dayKey = day.key
        try await saveSession(made)
        return made
    }

    func saveSession(_ session: SessionEntry) async throws {
        if let state = session.engineState, state.count > Self.engineStateWarningBytes {
            print("😡 ERROR: The saved session for \(session.dayKey) is \(state.count) bytes. A Firestore document cannot be larger than 1 MB.")
        }
        let data = try Firestore.Encoder().encode(session)
        try await sessions.document(session.dayKey).setData(data)
    }

    func doneDays() async throws -> Set<SummaDay> {
        // `whereField` asks Firestore for only the documents whose isDone field is true,
        // so the big saved sessions of unfinished days are not downloaded.
        let snapshot = try await sessions.whereField("isDone", isEqualTo: true).getDocuments()
        var days: Set<SummaDay> = []
        for document in snapshot.documents {
            let entry = try document.data(as: SessionEntry.self)
            if let day = SummaDay(key: entry.dayKey) {
                days.insert(day)
            }
        }
        return days
    }

    // MARK: Progress

    func recordCompletion(
        articleID: String,
        day: SummaDay,
        finishedAt: Date,
        secondsSpent: Double
    ) async throws {
        var completion = LessonCompletion()
        completion.articleID = articleID
        completion.sessionDayKey = day.key
        completion.finishedAt = finishedAt
        completion.secondsSpent = secondsSpent
        // A new document with an id Firestore makes up.
        let document = completions.document()
        let data = try Firestore.Encoder().encode(completion)
        try await document.setData(data)
    }

    func finishedArticleIDs() async throws -> Set<String> {
        let snapshot = try await completions.getDocuments()
        var ids: Set<String> = []
        for document in snapshot.documents {
            let completion = try document.data(as: LessonCompletion.self)
            ids.insert(completion.articleID)
        }
        return ids
    }

    // MARK: Quiz answers

    func recordAnswer(
        questionID: String,
        version: Int,
        chosenIndex: Int,
        isCorrect: Bool,
        isReview: Bool,
        at date: Date
    ) async throws {
        var answer = QuizAnswer()
        answer.questionID = questionID
        answer.questionVersion = version
        answer.chosenIndex = chosenIndex
        answer.isCorrect = isCorrect
        answer.isReview = isReview
        answer.answeredAt = date
        let document = answersCollection.document()
        let data = try Firestore.Encoder().encode(answer)
        try await document.setData(data)
    }

    func answers() async throws -> [QuizAnswer] {
        let snapshot = try await answersCollection.getDocuments()
        var list: [QuizAnswer] = []
        for document in snapshot.documents {
            list.append(try document.data(as: QuizAnswer.self))
        }
        // Oldest first.
        return list.sorted { $0.answeredAt < $1.answeredAt }
    }

    // MARK: Bookmarks

    func bookmarkIDs() async throws -> [String] {
        let snapshot = try await bookmarks.getDocuments()
        var list: [Bookmark] = []
        for document in snapshot.documents {
            list.append(try document.data(as: Bookmark.self))
        }
        // Newest first.
        let sorted = list.sorted { $0.createdAt > $1.createdAt }
        var ids: [String] = []
        for bookmark in sorted {
            ids.append(bookmark.targetID)
        }
        return ids
    }

    @discardableResult
    func toggleBookmark(_ id: String, at date: Date) async throws -> Bool {
        let document = bookmarks.document(id)
        let snapshot = try await document.getDocument()
        if snapshot.exists {
            try await document.delete()
            return false
        }
        var bookmark = Bookmark()
        bookmark.targetID = id
        bookmark.createdAt = date
        let data = try Firestore.Encoder().encode(bookmark)
        try await document.setData(data)
        return true
    }

    // MARK: Profile

    func profile() async throws -> Profile? {
        let snapshot = try await profileDocument.getDocument()
        guard snapshot.exists else {
            return nil
        }
        return try snapshot.data(as: Profile.self)
    }

    func saveProfile(_ profile: Profile) async throws {
        let data = try Firestore.Encoder().encode(profile)
        try await profileDocument.setData(data)
    }
}
