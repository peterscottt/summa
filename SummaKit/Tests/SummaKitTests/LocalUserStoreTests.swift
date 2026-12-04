import Foundation
import Testing
@testable import SummaKit

/// Deletes a test's temporary file, if the test made one.
private func removeFile(at url: URL) {
    guard FileManager.default.fileExists(atPath: url.path) else { return }
    do {
        try FileManager.default.removeItem(at: url)
    } catch {
        print("😡 ERROR: Could not delete the test file \(url.path). \(error.localizedDescription)")
    }
}

@MainActor
@Suite struct LocalUserStoreTests {
    private func tempURL() -> URL {
        FileManager.default.temporaryDirectory
            .appending(path: "LocalUserStoreTests-\(UUID().uuidString).json")
    }

    @Test func settingsStartWithDefaultsAndSave() async throws {
        let store = LocalUserStore(inMemory: true)
        var first = try await store.settings()
        #expect(first.defaultMinutes == 15)
        #expect(first.measuredWordsPerMinute == nil)
        first.defaultMinutes = 20
        #expect(try await store.settings().defaultMinutes == 15)
        try await store.saveSettings(first)
        #expect(try await store.settings().defaultMinutes == 20)
    }

    @Test func oneSessionPerDay() async throws {
        let store = LocalUserStore(inMemory: true)
        let monday = SummaDay(year: 2026, month: 11, day: 23)
        let tuesday = SummaDay(year: 2026, month: 11, day: 24)
        #expect(try await store.existingSession(for: monday) == nil)

        var session = try await store.session(for: monday)
        session.minutesSet = 10
        session.engineState = Data([1, 2, 3])
        try await store.saveSession(session)

        let again = try await store.session(for: monday)
        #expect(again == session)
        #expect(again.minutesSet == 10)
        #expect(again.engineState == Data([1, 2, 3]))

        let other = try await store.session(for: tuesday)
        #expect(other.dayKey == "2026-11-24")
        #expect(other.isDone == false)

        let mondayAfter = try await store.session(for: monday)
        #expect(mondayAfter == session)
        #expect(mondayAfter.minutesSet == 10)
    }

    @Test func completionsGiveFinishedArticles() async throws {
        let store = LocalUserStore(inMemory: true)
        let day = SummaDay(year: 2026, month: 11, day: 24)
        #expect(try await store.finishedArticleIDs().isEmpty)
        try await store.recordCompletion(articleID: "I-II.1.1", day: day, finishedAt: Date(timeIntervalSince1970: 100), secondsSpent: 240)
        try await store.recordCompletion(articleID: "I-II.1.2", day: day, finishedAt: Date(timeIntervalSince1970: 500), secondsSpent: 300)
        #expect(try await store.finishedArticleIDs() == ["I-II.1.1", "I-II.1.2"])
    }

    @Test func answersAreKeptOldestFirst() async throws {
        let store = LocalUserStore(inMemory: true)
        try await store.recordAnswer(questionID: "q2", version: 1, chosenIndex: 2, isCorrect: false, isReview: false,
                                     at: Date(timeIntervalSince1970: 200))
        try await store.recordAnswer(questionID: "q1", version: 3, chosenIndex: 0, isCorrect: true, isReview: true,
                                     at: Date(timeIntervalSince1970: 100))
        let answers = try await store.answers()
        #expect(answers.map(\.questionID) == ["q1", "q2"])
        #expect(answers[0].questionVersion == 3)
        #expect(answers[0].isCorrect)
        #expect(answers[0].isReview)
        #expect(answers[1].chosenIndex == 2)
        #expect(answers[1].isCorrect == false)
    }

    @Test func eraseAllRemovesEverything() async throws {
        let store = LocalUserStore(inMemory: true)
        let day = SummaDay(year: 2026, month: 11, day: 24)
        var settings = try await store.settings()
        settings.defaultMinutes = 30
        try await store.saveSettings(settings)
        var session = try await store.session(for: day)
        session.isDone = true
        try await store.saveSession(session)
        try await store.recordCompletion(articleID: "I-II.1.1", day: day, finishedAt: Date(), secondsSpent: 1)
        try await store.recordAnswer(questionID: "q", version: 1, chosenIndex: 0, isCorrect: true, isReview: false, at: Date())
        try await store.toggleBookmark("I-II.1", at: Date())
        var profile = Profile()
        profile.displayName = "Thomas"
        try await store.saveProfile(profile)

        try await store.eraseAll()
        #expect(try await store.finishedArticleIDs().isEmpty)
        #expect(try await store.answers().isEmpty)
        #expect(try await store.doneDays().isEmpty)
        #expect(try await store.existingSession(for: day) == nil)
        #expect(try await store.profile() == nil)
        #expect(try await store.bookmarkIDs().isEmpty)
        #expect(try await store.settings() == ReaderSettings())
    }

    @Test func storeReportsDoneDaysAndAnswerSummaries() async throws {
        let store = LocalUserStore(inMemory: true)
        let nov23 = SummaDay(year: 2026, month: 11, day: 23)
        let nov24 = SummaDay(year: 2026, month: 11, day: 24)
        var done = try await store.session(for: nov23)
        done.isDone = true
        try await store.saveSession(done)
        _ = try await store.session(for: nov24)
        #expect(try await store.doneDays() == [nov23])

        try await store.recordAnswer(questionID: "q1", version: 1, chosenIndex: 0, isCorrect: false, isReview: false,
                                     at: Date(timeIntervalSince1970: 5))
        #expect(try await store.answerSummaries()
            == [AnswerSummary(questionID: "q1", isCorrect: false, isReview: false, answeredAt: Date(timeIntervalSince1970: 5))])
    }

    @Test func bookmarksToggleAndListNewestFirst() async throws {
        let store = LocalUserStore(inMemory: true)
        #expect(try await store.bookmarkIDs().isEmpty)
        #expect(try await store.toggleBookmark("I-II.1", at: Date(timeIntervalSince1970: 1)) == true)
        #expect(try await store.toggleBookmark("I-II.1.2", at: Date(timeIntervalSince1970: 2)) == true)
        #expect(try await store.bookmarkIDs() == ["I-II.1.2", "I-II.1"])
        #expect(try await store.isBookmarked("I-II.1"))
        #expect(try await store.toggleBookmark("I-II.1", at: Date(timeIntervalSince1970: 3)) == false)
        #expect(try await store.isBookmarked("I-II.1") == false)
        #expect(try await store.bookmarkIDs() == ["I-II.1.2"])
        try await store.eraseAll()
        #expect(try await store.bookmarkIDs().isEmpty)
    }

    @Test func profileIsNilUntilSaved() async throws {
        let store = LocalUserStore(inMemory: true)
        #expect(try await store.profile() == nil)
        var profile = Profile()
        profile.displayName = "Thomas"
        profile.joinedAt = Date(timeIntervalSince1970: 1000)
        try await store.saveProfile(profile)
        #expect(try await store.profile() == profile)
        #expect(profile.showsProgress == false)
        #expect(profile.streakCount == 0)
        #expect(profile.articlesFinished == 0)

        profile.showsProgress = true
        profile.streakCount = 3
        profile.articlesFinished = 7
        try await store.saveProfile(profile)
        #expect(try await store.profile() == profile)
    }

    @Test func everythingIsReadBackFromTheFile() async throws {
        let url = tempURL()
        defer { removeFile(at: url) }
        let day = SummaDay(year: 2026, month: 11, day: 24)

        let a = LocalUserStore(fileURL: url)
        var settings = ReaderSettings()
        settings.defaultMinutes = 25
        settings.startDate = Date(timeIntervalSince1970: 86_400)
        settings.textSizeStep = 2
        try await a.saveSettings(settings)
        var session = try await a.session(for: day)
        session.engineState = Data([9, 8, 7])
        session.isDone = true
        try await a.saveSession(session)
        try await a.recordCompletion(articleID: "I-II.1.1", day: day, finishedAt: Date(timeIntervalSince1970: 100), secondsSpent: 240)
        try await a.recordAnswer(questionID: "q1", version: 2, chosenIndex: 1, isCorrect: true, isReview: false,
                                 at: Date(timeIntervalSince1970: 50))
        try await a.toggleBookmark("I-II.1", at: Date(timeIntervalSince1970: 60))
        var profile = Profile()
        profile.displayName = "Thomas"
        profile.joinedAt = Date(timeIntervalSince1970: 1000)
        profile.showsProgress = true
        profile.streakCount = 3
        try await a.saveProfile(profile)

        let b = LocalUserStore(fileURL: url)
        #expect(try await b.settings() == settings)
        #expect(try await b.existingSession(for: day) == session)
        #expect(try await b.finishedArticleIDs() == ["I-II.1.1"])
        #expect(try await b.answers() == (try await a.answers()))
        #expect(try await b.bookmarkIDs() == ["I-II.1"])
        #expect(try await b.doneDays() == [day])
        #expect(try await b.profile() == profile)
    }

    @Test func inMemoryWritesNoFile() async throws {
        let url = tempURL()
        defer { removeFile(at: url) }
        let store = LocalUserStore(inMemory: true, fileURL: url)
        var settings = ReaderSettings()
        settings.defaultMinutes = 20
        try await store.saveSettings(settings)
        #expect(FileManager.default.fileExists(atPath: url.path) == false)
    }

    @Test func eraseAllEmptiesTheFileToo() async throws {
        let url = tempURL()
        defer { removeFile(at: url) }
        let a = LocalUserStore(fileURL: url)
        try await a.toggleBookmark("I-II.1", at: Date(timeIntervalSince1970: 1))
        try await a.eraseAll()
        let b = LocalUserStore(fileURL: url)
        #expect(try await b.bookmarkIDs().isEmpty)
    }

    @Test func unreadableFileStartsEmpty() async throws {
        let url = tempURL()
        defer { removeFile(at: url) }
        try Data("not json".utf8).write(to: url)
        let a = LocalUserStore(fileURL: url)
        #expect(try await a.settings() == ReaderSettings())
        #expect(try await a.bookmarkIDs().isEmpty)

        var settings = ReaderSettings()
        settings.defaultMinutes = 40
        try await a.saveSettings(settings)
        let b = LocalUserStore(fileURL: url)
        #expect(try await b.settings() == settings)
    }
}
