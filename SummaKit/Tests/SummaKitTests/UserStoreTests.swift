import Foundation
import Testing
@testable import SummaKit

@MainActor
@Test func settingsAreCreatedOnceWithDefaults() throws {
    let store = try UserStore(inMemory: true)
    let first = try store.settings()
    #expect(first.defaultMinutes == 15)
    #expect(first.measuredWordsPerMinute == nil)
    first.defaultMinutes = 20
    try store.save()
    let second = try store.settings()
    #expect(second.defaultMinutes == 20)
    #expect(first === second)
}

@MainActor
@Test func oneSessionPerDay() throws {
    let store = try UserStore(inMemory: true)
    let monday = SummaDay(year: 2026, month: 11, day: 23)
    let tuesday = SummaDay(year: 2026, month: 11, day: 24)
    #expect(try store.existingSession(for: monday) == nil)

    let session = try store.session(for: monday)
    session.minutesSet = 10
    session.engineState = Data([1, 2, 3])
    try store.save()

    let again = try store.session(for: monday)
    #expect(again === session)
    #expect(again.minutesSet == 10)
    #expect(again.engineState == Data([1, 2, 3]))

    let other = try store.session(for: tuesday)
    #expect(other !== session)
    #expect(other.dayKey == "2026-11-24")
    #expect(other.isDone == false)
}

@MainActor
@Test func completionsGiveFinishedArticles() throws {
    let store = try UserStore(inMemory: true)
    let day = SummaDay(year: 2026, month: 11, day: 24)
    #expect(try store.finishedArticleIDs().isEmpty)
    try store.recordCompletion(articleID: "I-II.1.1", day: day, finishedAt: Date(timeIntervalSince1970: 100), secondsSpent: 240)
    try store.recordCompletion(articleID: "I-II.1.2", day: day, finishedAt: Date(timeIntervalSince1970: 500), secondsSpent: 300)
    #expect(try store.finishedArticleIDs() == ["I-II.1.1", "I-II.1.2"])
}

@MainActor
@Test func answersAreKeptOldestFirst() throws {
    let store = try UserStore(inMemory: true)
    try store.recordAnswer(questionID: "q2", version: 1, chosenIndex: 2, isCorrect: false, isReview: false,
                           at: Date(timeIntervalSince1970: 200))
    try store.recordAnswer(questionID: "q1", version: 3, chosenIndex: 0, isCorrect: true, isReview: true,
                           at: Date(timeIntervalSince1970: 100))
    let answers = try store.answers()
    #expect(answers.map(\.questionID) == ["q1", "q2"])
    #expect(answers[0].questionVersion == 3)
    #expect(answers[0].isCorrect)
    #expect(answers[0].isReview)
    #expect(answers[1].chosenIndex == 2)
    #expect(answers[1].isCorrect == false)
}

@MainActor
@Test func eraseAllRemovesEverything() throws {
    let store = try UserStore(inMemory: true)
    let day = SummaDay(year: 2026, month: 11, day: 24)
    _ = try store.settings()
    try store.session(for: day).isDone = true
    try store.recordCompletion(articleID: "I-II.1.1", day: day, finishedAt: Date(), secondsSpent: 1)
    try store.recordAnswer(questionID: "q", version: 1, chosenIndex: 0, isCorrect: true, isReview: false, at: Date())
    try store.eraseAll()
    #expect(try store.finishedArticleIDs().isEmpty)
    #expect(try store.answers().isEmpty)
    #expect(try store.doneDays().isEmpty)
    #expect(try store.existingSession(for: day) == nil)
}
