import Foundation

/// A stand-in store that needs no account and no network. It keeps everything in
/// memory and, unless `inMemory` is true, also saves it as one JSON file so the
/// data is still there after the app is quit and opened again.
/// Used by unit tests, UI tests and previews. Real accounts use the Firestore store.
@MainActor
public final class LocalUserStore: UserStoring {
    /// Everything the store holds, in the shape written to the file.
    private struct Saved: Codable {
        var settings = ReaderSettings()
        var sessions: [SessionEntry] = []
        var completions: [LessonCompletion] = []
        var answers: [QuizAnswer] = []
        var bookmarks: [Bookmark] = []
        var profile: Profile?
    }

    /// Where the file goes when no other place is given.
    public static var defaultFileURL: URL {
        return URL.applicationSupportDirectory.appending(path: "LocalUserStore.json")
    }

    private var saved = Saved()
    /// Nil when nothing is written to disk.
    private let fileURL: URL?

    /// - Parameters:
    ///   - inMemory: true keeps nothing between launches and never touches the disk.
    ///   - fileURL: where to save. Leave nil for `defaultFileURL`.
    public init(inMemory: Bool = false, fileURL: URL? = nil) {
        self.fileURL = inMemory ? nil : (fileURL ?? Self.defaultFileURL)
        guard let url = self.fileURL, FileManager.default.fileExists(atPath: url.path) else { return }
        do {
            let data = try Data(contentsOf: url)
            saved = try JSONDecoder().decode(Saved.self, from: data)
        } catch {
            // A file this code cannot read (damaged, or from an older shape) is ignored
            // and the store starts empty. It is only test data.
            print("😡 ERROR: Could not read \(url.lastPathComponent): \(error.localizedDescription)")
        }
    }

    private func write() throws {
        guard let fileURL else { return }
        try FileManager.default.createDirectory(
            at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        let data = try JSONEncoder().encode(saved)
        try data.write(to: fileURL, options: .atomic)
    }

    public func eraseAll() async throws {
        saved = Saved()
        try write()
    }

    // MARK: Settings

    public func settings() async throws -> ReaderSettings {
        return saved.settings
    }

    public func saveSettings(_ settings: ReaderSettings) async throws {
        saved.settings = settings
        try write()
    }

    // MARK: Sessions

    public func existingSession(for day: SummaDay) async throws -> SessionEntry? {
        return saved.sessions.first { $0.dayKey == day.key }
    }

    public func session(for day: SummaDay) async throws -> SessionEntry {
        if let existing = try await existingSession(for: day) { return existing }
        var made = SessionEntry()
        made.dayKey = day.key
        saved.sessions.append(made)
        try write()
        return made
    }

    public func saveSession(_ session: SessionEntry) async throws {
        if let index = saved.sessions.firstIndex(where: { $0.dayKey == session.dayKey }) {
            saved.sessions[index] = session
        } else {
            saved.sessions.append(session)
        }
        try write()
    }

    public func doneDays() async throws -> Set<SummaDay> {
        return Set(saved.sessions.filter(\.isDone).compactMap { SummaDay(key: $0.dayKey) })
    }

    // MARK: Progress

    public func recordCompletion(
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
        saved.completions.append(completion)
        try write()
    }

    public func finishedArticleIDs() async throws -> Set<String> {
        return Set(saved.completions.map(\.articleID))
    }

    // MARK: Quiz answers

    public func recordAnswer(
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
        saved.answers.append(answer)
        try write()
    }

    public func answers() async throws -> [QuizAnswer] {
        return saved.answers.sorted { $0.answeredAt < $1.answeredAt }
    }

    // MARK: Bookmarks

    public func bookmarkIDs() async throws -> [String] {
        return saved.bookmarks.sorted { $0.createdAt > $1.createdAt }.map(\.targetID)
    }

    @discardableResult
    public func toggleBookmark(_ id: String, at date: Date) async throws -> Bool {
        if let index = saved.bookmarks.firstIndex(where: { $0.targetID == id }) {
            saved.bookmarks.remove(at: index)
            try write()
            return false
        }
        var bookmark = Bookmark()
        bookmark.targetID = id
        bookmark.createdAt = date
        saved.bookmarks.append(bookmark)
        try write()
        return true
    }

    // MARK: Profile

    public func profile() async throws -> Profile? {
        return saved.profile
    }

    public func saveProfile(_ profile: Profile) async throws {
        saved.profile = profile
        try write()
    }
}
