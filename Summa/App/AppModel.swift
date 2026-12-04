import Foundation
import Observation
import SummaKit

/// Glue between the session engine, the bundled content and the saved data.
/// Every change is made here in memory first, so the screen updates at once, and is then saved to the store in the background.
@MainActor
@Observable
final class AppModel {
    static let section = "happiness"

    let content: ContentStore
    let store: any UserStoring

    /// False until `load()` has read the saved data. The app shows a spinner until then.
    private(set) var isLoaded = false
    /// The saved settings, kept in memory.
    private var settings = ReaderSettings()
    /// The saved session for `day`, nil until one is started.
    private var session: SessionEntry?
    /// Every quiz answer, for the review queue.
    private var answers: [AnswerSummary] = []
    /// Days whose session was finished, for the streak.
    private var doneDays: Set<SummaDay> = []

    private(set) var engine: SessionEngine
    /// The Summa day the current engine belongs to.
    private(set) var day: SummaDay
    /// Every article finished as a lesson, on any day.
    private(set) var finished: Set<String> = []
    private(set) var streak = Streak.evaluate(doneDays: [], today: SummaDay(year: 2000, month: 1, day: 1))
    private(set) var lastError: String?
    /// Set when `load()` could not read the saved data. The app then shows a retry screen instead of an empty account, so nothing saved is overwritten by mistake.
    private(set) var loadError: String?

    /// True while the lesson flow covers the Today screen. The clock only runs then.
    var showingSession = false
    /// The term whose card is open over the reading text.
    var openTerm: Term?

    /// Which of the three tabs is showing.
    var tab: AppTab = .map
    /// Where the reader is inside the Map tab. Today's question is on top at launch.
    var mapScreen: MapScreen = .today
    var showingSettings = false
    /// The concept whose page is open in the Mastery tab. Nil shows the tree.
    var masteryConceptID: String?
    /// True until the reader has been through the welcome and pace screens.
    private(set) var needsSignup = false
    /// The pace chosen at signup. Used for the finish estimate, not for the daily minutes.
    private(set) var minutesPerDay = 15
    /// The reader's public profile. Nil until they have typed a display name.
    private(set) var profile: Profile?
    private(set) var reminderOn = false
    private(set) var reminderTime = Date()
    private var textSizeStep = 0
    /// Where the reader is inside the Book tab.
    var bookPath: [BookRoute] = []
    /// Bookmarked question and article ids, newest first.
    private(set) var bookmarks: [String] = []
    /// Reading text size in points, from the saved text size step.
    private(set) var readingSize: CGFloat = 18

    private let now: () -> Date
    private let skipSignup: Bool
    private let clockSpeed: Double
    private var lastTick: Date?
    private var isInFront = false
    private var unsavedSeconds = 0.0

    init(
        content: ContentStore, store: any UserStoring, now: @escaping () -> Date = Date.init,
        clockSpeed: Double = 1, skipSignup: Bool = false
    ) {
        self.skipSignup = skipSignup
        self.content = content
        self.store = store
        self.now = now
        self.clockSpeed = clockSpeed
        let today = SummaDay(containing: now())
        day = today
        engine = SessionEngine(section: Self.section)
    }

    /// True when the reader has not typed a display name yet.
    var needsName: Bool {
        return profile == nil && !skipSignup
    }

    static let displayNameLimit = 30

    /// A display name with the spaces at both ends removed, cut to 30 characters.
    static func cleanDisplayName(_ name: String) -> String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return String(trimmed.prefix(displayNameLimit))
    }

    /// The app as it really runs: bundled content, and the store it is handed.
    ///
    /// Launch arguments for testing:
    /// - `-summaNow 2026-11-25T02:59:00` pretends it is that local time.
    /// - `-clockSpeed 60` makes the session clock run faster.
    /// - `-skipSignup YES` goes straight to Today on a fresh install.
    static func live(store: any UserStoring) throws -> AppModel {
        guard let url = Bundle.main.url(forResource: "content", withExtension: "json") else {
            print("😡 ERROR: The app bundle has no content.json.")
            throw CocoaError(.fileNoSuchFile)
        }
        let defaults = UserDefaults.standard
        var now: () -> Date = Date.init
        if let text = defaults.string(forKey: LaunchArgument.summaNow.rawValue) {
            let style = Date.ISO8601FormatStyle(timeZone: .current)
                .year().month().day()
                .dateSeparator(.dash)
                .time(includingFractionalSeconds: false)
                .timeSeparator(.colon)
            do {
                let fixed = try Date(text, strategy: style)
                now = { fixed }
            } catch {
                print("😡 ERROR: Could not read -summaNow \(text). Use yyyy-MM-ddTHH:mm:ss. \(error.localizedDescription)")
            }
        }
        let speed = defaults.double(forKey: LaunchArgument.clockSpeed.rawValue)
        return AppModel(
            content: try ContentStore.load(url: url),
            store: store,
            now: now,
            clockSpeed: speed > 0 ? speed : 1,
            skipSignup: defaults.bool(forKey: LaunchArgument.skipSignup.rawValue)
        )
    }

    /// The stand-in store used with `-localStore YES`. `-inMemoryStore YES` keeps nothing between launches. `-resetStore YES` deletes the saved data file first.
    static func makeLocalStore() throws -> LocalUserStore {
        let defaults = UserDefaults.standard
        let inMemory = defaults.bool(forKey: LaunchArgument.inMemoryStore.rawValue)
        // The old file must go before the store is created.
        if defaults.bool(forKey: LaunchArgument.resetStore.rawValue) {
            let file = LocalUserStore.defaultFileURL
            if FileManager.default.fileExists(atPath: file.path) {
                try FileManager.default.removeItem(at: file)
            }
        }
        return LocalUserStore(inMemory: inMemory)
    }

    // MARK: What the screens read

    var step: SessionStep {
        return engine.step
    }

    /// A session was started today and is not finished.
    var isMidSession: Bool {
        return engine.step != .setup && engine.step != .done
    }

    /// Today's session has been finished. Stays true while the reader is in an extra article.
    var isDoneToday: Bool {
        return engine.isDayDone
    }

    /// Minutes left for the top of a lesson screen. Nil in an extra article, where no minutes are being counted down.
    var minutesLeft: Int? {
        return engine.isDayDone ? nil : engine.minutesLeft
    }

    /// The article the reader is in, or would start next.
    var currentArticle: Article? {
        if let id = engine.step.articleID, let article = content.article(id) {
            return article
        }
        return content.nextArticle(section: Self.section, finished: finished)
    }

    func question(of article: Article) -> Question? {
        return content.bundle.questions.first { $0.id == article.questionID }
    }

    /// The words a pointer points at, or nil if the pointer does not match the text.
    func quoteText(at pointer: TextPointer) -> String? {
        do {
            return try content.text(at: pointer)
        } catch {
            print("😡 ERROR: Could not read the text at \(pointer). \(error.localizedDescription)")
            return nil
        }
    }

    func location(of article: Article) -> [String] {
        guard let question = question(of: article) else {
            print("😡 ERROR: Article \(article.id) has no question.")
            return []
        }
        return ["Part \(question.partID)", "Question \(question.number)", "Article \(article.number)"]
    }

    /// Article numbers in a question that are finished as lessons.
    func finishedNumbers(in question: Question) -> Set<Int> {
        return Set(content.bundle.articles.filter { $0.questionID == question.id && finished.contains($0.id) }.map(\.number))
    }

    func status(of question: Question) -> ReadStatus {
        let read = finishedNumbers(in: question).count
        if read >= question.articleCount && question.articleCount > 0 { return .read }
        if read > 0 { return .inProgress }
        // The question holding today's lesson counts as in progress.
        if !isDoneToday, currentArticle?.questionID == question.id, !finished.isEmpty || isMidSession {
            return .inProgress
        }
        return .notRead
    }

    // MARK: Map

    /// The treatise that holds the lessons. v1 has one.
    var treatise: Treatise? {
        return content.bundle.treatises.first { $0.id == Self.section }
    }

    var treatiseQuestions: [Question] {
        return content.bundle.questions.filter { $0.treatiseID == Self.section }.sorted { $0.number < $1.number }
    }

    private var treatiseArticles: [Article] {
        let ids = Set(treatiseQuestions.map(\.id))
        return content.bundle.articles.filter { ids.contains($0.questionID) }
    }

    /// Finished articles over all articles of the treatise, 0 to 1.
    var treatiseProgress: Double {
        let all = treatiseArticles
        guard !all.isEmpty else { return 0 }
        return Double(all.filter { finished.contains($0.id) }.count) / Double(all.count)
    }

    /// How long the rest of the treatise takes at a given pace: words left at
    /// 200 a minute, plus 2 minutes an article for cards and quiz.
    func finishEstimate(minutesPerDay: Int) -> String {
        let left = treatiseArticles.filter { !finished.contains($0.id) }
        guard !left.isEmpty else { return "Read" }
        let minutes = left.reduce(0.0) {
            $0 + Double($1.wordCount) / SessionEngine.startingWordsPerMinute + SessionEngine.overheadMinutesPerArticle
        }
        let days = Int((minutes / Double(max(5, minutesPerDay))).rounded(.up))
        return days == 1 ? "About 1 day" : "About \(days) days"
    }

    // MARK: Mastery

    /// Finished lesson articles that have this concept as a key term.
    func finishedUses(of conceptID: String) -> Int {
        return content.uses(ofConcept: conceptID).filter { finished.contains($0.id) }.count
    }

    func masteryLevel(of conceptID: String) -> MasteryLevel {
        return Mastery.level(finishedUses: finishedUses(of: conceptID))
    }

    /// One line for the tree's card and the concept page, such as
    /// "Met · read in 1 article · 1 more to learn".
    func masterySummary(of conceptID: String) -> String {
        let uses = finishedUses(of: conceptID)
        let level = masteryLevel(of: conceptID)
        guard level != .locked else { return "Locked · not met yet" }
        var parts = [level.name, "read in \(uses) \(uses == 1 ? "article" : "articles")"]
        if let more = Mastery.usesToNextLevel(finishedUses: uses) {
            parts.append("\(more) more to \(level == .met ? "learn" : "master")")
        }
        return parts.joined(separator: " · ")
    }

    // MARK: Signup and settings

    func finishSignup(minutesPerDay: Int) {
        setMinutesPerDay(minutesPerDay)
        settings.startDate = now()
        needsSignup = false
        saveSettings()
    }

    /// Saves the reader's display name and whether they share their progress.
    /// The first call makes the profile. An empty name is refused.
    func saveProfile(displayName: String, showsProgress: Bool) {
        let name = Self.cleanDisplayName(displayName)
        guard !name.isEmpty else {
            print("😡 ERROR: Tried to save a profile with an empty display name.")
            return
        }
        var changed = profile ?? Profile()
        if profile == nil {
            changed.joinedAt = now()
        }
        changed.displayName = name
        changed.showsProgress = showsProgress
        profile = changed
        updateProfileCounts()
    }

    /// Copies the streak and the finished count into the profile, then saves it in the background.
    private func updateProfileCounts() {
        // A reader with no profile yet has nothing to update.
        guard var changed = profile else { return }
        // The two numbers are only saved while the reader shares them. Otherwise they are saved as 0.
        if changed.showsProgress {
            changed.streakCount = streak.count
            changed.articlesFinished = finished.count
        } else {
            changed.streakCount = 0
            changed.articlesFinished = 0
        }
        profile = changed
        let copy = changed
        Task {
            do {
                try await store.saveProfile(copy)
            } catch {
                print("😡 ERROR: Could not save the profile. \(error.localizedDescription)")
                lastError = "\(error)"
            }
        }
    }

    func setMinutesPerDay(_ minutes: Int) {
        settings.defaultMinutes = SessionEngine.clampMinutes(minutes)
        minutesPerDay = settings.defaultMinutes
        saveSettings()
    }

    /// Saves the settings in the background, so the screen never waits for the store.
    private func saveSettings() {
        let copy = settings
        Task {
            do {
                try await store.saveSettings(copy)
            } catch {
                print("😡 ERROR: Could not save the settings. \(error.localizedDescription)")
                lastError = "\(error)"
            }
        }
    }

    /// Erases everything this reader has saved, the profile included.
    /// Used by Delete Account. It waits for the store, so the caller knows it finished.
    func eraseAllSavedData() async throws {
        try await store.eraseAll()
    }

    var textSizeName: String {
        return ["Small", "Medium", "Large", "Larger", "Largest"][min(4, max(0, textSizeStep + 1))]
    }

    func saveReminder(on: Bool, time: Date) {
        let parts = Calendar.current.dateComponents([.hour, .minute], from: time)
        settings.reminderOn = on
        settings.reminderMinuteOfDay = (parts.hour ?? 8) * 60 + (parts.minute ?? 0)
        reminderOn = on
        reminderTime = time
        saveSettings()
    }

    // MARK: Book

    func toggleBookmark(_ id: String) {
        // Newest first, so a new bookmark goes at the top of the list.
        if bookmarks.contains(id) {
            bookmarks.removeAll { $0 == id }
        } else {
            bookmarks.insert(id, at: 0)
        }
        let moment = now()
        Task {
            do {
                try await store.toggleBookmark(id, at: moment)
            } catch {
                print("😡 ERROR: Could not change the bookmark on \(id). \(error.localizedDescription)")
                lastError = "\(error)"
            }
        }
    }

    private static let readingSizes: [CGFloat] = [16, 18, 20, 22, 24]

    /// Steps the reading text to the next size, wrapping back to the smallest.
    func cycleTextSize() {
        settings.textSizeStep = settings.textSizeStep >= 3 ? -1 : settings.textSizeStep + 1
        textSizeStep = settings.textSizeStep
        readingSize = Self.size(forStep: settings.textSizeStep)
        saveSettings()
    }

    func setTextSizeStep(_ step: Int) {
        settings.textSizeStep = min(3, max(-1, step))
        textSizeStep = settings.textSizeStep
        readingSize = Self.size(forStep: settings.textSizeStep)
        saveSettings()
    }

    private static func size(forStep step: Int) -> CGFloat {
        return readingSizes[min(readingSizes.count - 1, max(0, step + 1))]
    }

    // MARK: Actions

    func begin(minutes: Int, intention: String) {
        // Questions missed in earlier sessions come back first.
        let review = ReviewQueue.pending(answers: answers)
        change { engine in
            engine.start(
                minutes: minutes, intention: intention, content: content,
                finishedBefore: finished, reviewQuestionIDs: review
            )
            return []
        }
    }

    /// After today's session is done: opens the next article as an extra lesson.
    func keepReading() {
        change { engine in
            engine.keepReading(content: content, finishedBefore: finished)
            return []
        }
        showingSession = true
    }

    func advance() {
        change { engine in
            engine.advance(content: content, finishedBefore: finished)
        }
    }

    func answer(_ index: Int) {
        change { engine in
            engine.answer(index, content: content)
        }
    }

    /// Called about once a second while the app is in front.
    func tick() {
        guard isInFront, showingSession, engine.isClockRunning else {
            lastTick = nil
            return
        }
        let moment = Date()
        if let lastTick {
            // A long gap means the app was asleep. That time does not count.
            let elapsed = min(moment.timeIntervalSince(lastTick), 5) * clockSpeed
            engine.tick(elapsed)
            unsavedSeconds += elapsed
            if unsavedSeconds >= 10 {
                persist()
            }
        }
        lastTick = moment
    }

    /// The app left the foreground, or the reader closed the lesson.
    func pause() {
        isInFront = false
        lastTick = nil
        persist()
    }

    /// The app came back to the foreground. Starts a new day if 3 AM has passed
    /// and no session is in progress. A session in progress keeps its own day.
    func resume() {
        isInFront = true
        let today = SummaDay(containing: now())
        if today != day && !isMidSession {
            showingSession = false
            startDay(today)
        }
    }

    /// A new Summa day began while the app was open. Nothing is read from the store: the finished articles, bookmarks and settings in memory are still right, and a day that has only just begun has no saved session yet.
    private func startDay(_ today: SummaDay) {
        day = today
        engine = SessionEngine(section: Self.section)
        session = nil
        refreshStreak()
    }

    func closeSession() {
        showingSession = false
        lastTick = nil
        persist()
    }

    // MARK: Saving

    private func change(_ body: (inout SessionEngine) -> [SessionEvent]) {
        var copy = engine
        let events = body(&copy)
        engine = copy
        for event in events {
            switch event {
            case let .answered(questionID, version, chosenIndex, isCorrect):
                saveAnswer(
                    questionID: questionID, version: version, chosenIndex: chosenIndex,
                    isCorrect: isCorrect, isReview: false
                )
            case let .reviewAnswered(questionID, version, chosenIndex, isCorrect):
                saveAnswer(
                    questionID: questionID, version: version, chosenIndex: chosenIndex,
                    isCorrect: isCorrect, isReview: true
                )
            case let .articleFinished(articleID, secondsSpent):
                saveCompletion(articleID: articleID, secondsSpent: secondsSpent)
            case .sessionDone:
                break
            }
        }
        persist()
        if engine.step == .done {
            refreshStreak()
            updateProfileCounts()
        }
    }

    /// Adds the answer to the list in memory, then saves it in the background.
    private func saveAnswer(questionID: String, version: Int, chosenIndex: Int, isCorrect: Bool, isReview: Bool) {
        let moment = now()
        answers.append(
            AnswerSummary(questionID: questionID, isCorrect: isCorrect, isReview: isReview, answeredAt: moment)
        )
        Task {
            do {
                try await store.recordAnswer(
                    questionID: questionID, version: version, chosenIndex: chosenIndex,
                    isCorrect: isCorrect, isReview: isReview, at: moment
                )
            } catch {
                print("😡 ERROR: Could not save the answer to \(questionID). \(error.localizedDescription)")
                lastError = "\(error)"
            }
        }
    }

    /// Marks the article finished in memory, then saves it in the background.
    private func saveCompletion(articleID: String, secondsSpent: Double) {
        finished.insert(articleID)
        let today = day
        let moment = now()
        Task {
            do {
                try await store.recordCompletion(
                    articleID: articleID, day: today, finishedAt: moment, secondsSpent: secondsSpent
                )
            } catch {
                print("😡 ERROR: Could not save that \(articleID) was finished. \(error.localizedDescription)")
                lastError = "\(error)"
            }
        }
    }

    private func persist() {
        unsavedSeconds = 0
        guard engine.step != .setup else { return }
        var record = session ?? SessionEntry()
        record.dayKey = day.key
        record.minutesSet = engine.minutesSet
        record.intention = engine.intention
        record.activeSeconds = engine.activeSeconds
        // Once the day is done it stays done, even halfway through an extra article.
        record.isDone = engine.isDayDone
        if record.startedAt == nil {
            record.startedAt = now()
        }
        do {
            record.engineState = try JSONEncoder().encode(engine)
        } catch {
            print("😡 ERROR: Could not save today's session. \(error.localizedDescription)")
            lastError = "\(error)"
            return
        }
        session = record
        if record.isDone {
            doneDays.insert(day)
        }
        let copy = record
        Task {
            do {
                try await store.saveSession(copy)
            } catch {
                print("😡 ERROR: Could not save today's session. \(error.localizedDescription)")
                lastError = "\(error)"
            }
        }
    }

    /// Reads everything from the store once. After this the app only reads its own properties.
    func load() async {
        loadError = nil
        day = SummaDay(containing: now())
        engine = SessionEngine(section: Self.section)
        do {
            settings = try await store.settings()
            finished = try await store.finishedArticleIDs()
            bookmarks = try await store.bookmarkIDs()
            answers = try await store.answerSummaries()
            doneDays = try await store.doneDays()
            session = try await store.existingSession(for: day)
            profile = try await store.profile()
            textSizeStep = settings.textSizeStep
            readingSize = Self.size(forStep: settings.textSizeStep)
            minutesPerDay = settings.defaultMinutes
            needsSignup = settings.startDate == nil && !skipSignup
            reminderOn = settings.reminderOn
            reminderTime = Calendar.current.date(
                bySettingHour: settings.reminderMinuteOfDay / 60, minute: settings.reminderMinuteOfDay % 60,
                second: 0, of: now()
            ) ?? now()
            if let data = session?.engineState {
                engine = try JSONDecoder().decode(SessionEngine.self, from: data)
            }
        } catch {
            print("😡 ERROR: Could not load saved data for \(day.key). \(error.localizedDescription)")
            lastError = "\(error)"
            loadError = error.localizedDescription
        }
        refreshStreak()
        isLoaded = true
    }

    private func refreshStreak() {
        streak = Streak.evaluate(doneDays: doneDays, today: day)
    }
}

extension SessionStep {
    /// The article this step belongs to, if any.
    var articleID: String? {
        switch self {
        case .setup, .review, .reviewFeedback, .done:
            return nil
        case let .terms(articleID, _), let .objections(articleID), let .answer(articleID),
             let .replies(articleID), let .quiz(articleID, _), let .feedback(articleID, _, _):
            return articleID
        case let .handoff(nextArticleID):
            return nextArticleID
        }
    }
}
