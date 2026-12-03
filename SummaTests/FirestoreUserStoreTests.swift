import FirebaseAuth
import FirebaseFirestore
import Foundation
import SummaKit
import Testing
@testable import Summa

/// The real FirestoreUserStore, run against the Firebase Local Emulator.
/// Each test signs in a new reader, so tests never share data.
@MainActor
@Suite(.serialized, .enabled("The Firebase Local Emulator is not running") { await Emulator.isRunning() })
struct FirestoreUserStoreTests {
    private func newStore() async throws -> FirestoreUserStore {
        let reader = try await Emulator.signInNewReader()
        return FirestoreUserStore(uid: reader.uid)
    }

    @Test func settingsStartWithDefaultsAndSave() async throws {
        let store = try await newStore()
        var first = try await store.settings()
        #expect(first == ReaderSettings())
        #expect(first.defaultMinutes == 15)
        #expect(first.measuredWordsPerMinute == nil)
        first.defaultMinutes = 20
        first.startDate = Date(timeIntervalSince1970: 86_400)
        first.measuredWordsPerMinute = 212.5
        #expect(try await store.settings().defaultMinutes == 15)
        try await store.saveSettings(first)
        let back = try await store.settings()
        #expect(back.defaultMinutes == 20)
        #expect(back.startDate == Date(timeIntervalSince1970: 86_400))
        #expect(back.measuredWordsPerMinute == 212.5)
        #expect(back == first)
    }

    @Test func oneSessionPerDay() async throws {
        let store = try await newStore()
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
        let store = try await newStore()
        let day = SummaDay(year: 2026, month: 11, day: 24)
        #expect(try await store.finishedArticleIDs().isEmpty)
        try await store.recordCompletion(articleID: "I-II.1.1", day: day, finishedAt: Date(timeIntervalSince1970: 100), secondsSpent: 240)
        try await store.recordCompletion(articleID: "I-II.1.2", day: day, finishedAt: Date(timeIntervalSince1970: 500), secondsSpent: 300)
        #expect(try await store.finishedArticleIDs() == ["I-II.1.1", "I-II.1.2"])
    }

    @Test func answersAreKeptOldestFirst() async throws {
        let store = try await newStore()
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

    @Test func doneDaysAndAnswerSummaries() async throws {
        let store = try await newStore()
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
        let store = try await newStore()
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
        let store = try await newStore()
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
        let back = try await store.profile()
        #expect(back == profile)
        #expect(back?.showsProgress == true)
        #expect(back?.streakCount == 3)
        #expect(back?.articlesFinished == 7)
    }

    @Test func eraseAllRemovesEverything() async throws {
        let store = try await newStore()
        let day = SummaDay(year: 2026, month: 11, day: 24)
        var settings = try await store.settings()
        settings.defaultMinutes = 30
        try await store.saveSettings(settings)
        var session = try await store.session(for: day)
        session.isDone = true
        try await store.saveSession(session)
        try await store.recordCompletion(articleID: "I-II.1.1", day: day, finishedAt: Date(timeIntervalSince1970: 100), secondsSpent: 1)
        try await store.recordAnswer(questionID: "q", version: 1, chosenIndex: 0, isCorrect: true, isReview: false,
                                     at: Date(timeIntervalSince1970: 100))
        try await store.toggleBookmark("I-II.1", at: Date(timeIntervalSince1970: 100))
        var profile = Profile()
        profile.displayName = "Thomas"
        profile.joinedAt = Date(timeIntervalSince1970: 1000)
        try await store.saveProfile(profile)

        // Make sure the data really was saved before erasing it.
        #expect(try await store.settings().defaultMinutes == 30)
        #expect(try await store.profile() != nil)

        try await store.eraseAll()
        #expect(try await store.settings() == ReaderSettings())
        #expect(try await store.finishedArticleIDs().isEmpty)
        #expect(try await store.answers().isEmpty)
        #expect(try await store.doneDays().isEmpty)
        #expect(try await store.existingSession(for: day) == nil)
        #expect(try await store.bookmarkIDs().isEmpty)
        #expect(try await store.profile() == nil)
    }

    @Test func aLargeSessionStillSaves() async throws {
        let store = try await newStore()
        let day = SummaDay(year: 2026, month: 11, day: 24)
        var session = try await store.session(for: day)
        // Over the 500,000-byte warning, which only prints; the save must still work.
        session.engineState = Data(repeating: 7, count: 600_000)
        try await store.saveSession(session)
        let back = try await store.existingSession(for: day)
        #expect(back?.engineState?.count == 600_000)
    }
}
