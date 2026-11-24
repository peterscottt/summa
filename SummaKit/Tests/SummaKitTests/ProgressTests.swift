import Foundation
import Testing
@testable import SummaKit

// 2026-11-23 is a Monday. ISO week 48 runs Monday 23 to Sunday 29 November.
private func nov(_ day: Int) -> SummaDay {
    SummaDay(year: 2026, month: 11, day: day)
}

@Test func dayMathCrossesMonthsAndYears() {
    #expect(nov(30).adding(days: 1) == SummaDay(year: 2026, month: 12, day: 1))
    #expect(SummaDay(year: 2027, month: 1, day: 1).adding(days: -1) == SummaDay(year: 2026, month: 12, day: 31))
    #expect(nov(24).adding(days: -7) == nov(17))
    #expect(SummaDay(key: "2026-03-04") == SummaDay(year: 2026, month: 3, day: 4))
    #expect(SummaDay(key: "bad") == nil)
}

@Test func weeksStartOnMonday() {
    #expect(nov(22).weekKey == "2026-W47")
    #expect(nov(23).weekKey == "2026-W48")
    #expect(nov(29).weekKey == "2026-W48")
    #expect(SummaDay(year: 2027, month: 1, day: 1).weekKey == "2026-W53")
}

@Test func noHistoryMeansNoStreak() {
    let result = Streak.evaluate(doneDays: [], today: nov(24))
    #expect(result.count == 0)
    #expect(result.frozenDays.isEmpty)
    #expect(result.lastSeven == [.missed, .missed, .missed, .missed, .missed, .missed, .pending])
}

@Test func consecutiveDaysCount() {
    #expect(Streak.evaluate(doneDays: [nov(24)], today: nov(24)).count == 1)
    #expect(Streak.evaluate(doneDays: [nov(22), nov(23), nov(24)], today: nov(24)).count == 3)
}

@Test func todayNotDoneYetDoesNotBreakTheStreak() {
    let result = Streak.evaluate(doneDays: [nov(22), nov(23)], today: nov(24))
    #expect(result.count == 2)
    #expect(result.lastSeven.last == .pending)
}

@Test func oneMissedDayInAWeekIsFrozen() {
    let result = Streak.evaluate(doneDays: [nov(21), nov(22), nov(24)], today: nov(24))
    #expect(result.count == 3)
    #expect(result.frozenDays == [nov(23)])
    #expect(result.lastSeven == [.missed, .missed, .missed, .done, .done, .frozen, .done])
}

@Test func twoMissedDaysInOneWeekBreakTheStreak() {
    // Tuesday 24 and Wednesday 25 are both missed, in the same week.
    let result = Streak.evaluate(doneDays: [nov(23), nov(26)], today: nov(26))
    #expect(result.count == 1)
    #expect(result.frozenDays.isEmpty)
}

@Test func missesInDifferentWeeksEachGetAFreeze() {
    // Monday 23 (week 48) and Saturday 21 (week 47) are missed.
    let result = Streak.evaluate(doneDays: [nov(20), nov(22), nov(24)], today: nov(24))
    #expect(result.count == 3)
    #expect(result.frozenDays == [nov(23), nov(21)])
}

@Test func daysBeforeTheFirstSessionAreNeverFrozen() {
    let result = Streak.evaluate(doneDays: [nov(24)], today: nov(24))
    #expect(result.count == 1)
    #expect(result.frozenDays.isEmpty)
}

@Test func aFreezeCoversYesterdayWhileTodayIsPending() {
    let result = Streak.evaluate(doneDays: [nov(22)], today: nov(24))
    #expect(result.count == 1)
    #expect(result.frozenDays == [nov(23)])
    #expect(result.lastSeven.suffix(3) == [.done, .frozen, .pending])
}

private func answer(_ id: String, right: Bool, review: Bool = false, at seconds: Double) -> AnswerSummary {
    AnswerSummary(questionID: id, isCorrect: right, isReview: review, answeredAt: Date(timeIntervalSince1970: seconds))
}

@Test func onlyMissedQuestionsAreQueued() {
    #expect(ReviewQueue.pending(answers: []).isEmpty)
    #expect(ReviewQueue.pending(answers: [answer("q1", right: true, at: 1)]).isEmpty)
    #expect(ReviewQueue.pending(answers: [answer("q1", right: false, at: 1)]) == ["q1"])
}

@Test func aRightReviewAnswerClearsTheQuestion() {
    let answers = [
        answer("q1", right: false, at: 1),
        answer("q1", right: true, review: true, at: 2),
    ]
    #expect(ReviewQueue.pending(answers: answers).isEmpty)
}

@Test func aWrongReviewAnswerReturnsOnceMoreThenLeaves() {
    var answers = [
        answer("q1", right: false, at: 1),
        answer("q1", right: false, review: true, at: 2),
    ]
    #expect(ReviewQueue.pending(answers: answers) == ["q1"])
    answers.append(answer("q1", right: false, review: true, at: 3))
    #expect(ReviewQueue.pending(answers: answers).isEmpty)
}

@Test func atMostThreeOldestMissFirst() {
    // Given out of order on purpose.
    let answers = [
        answer("q3", right: false, at: 3),
        answer("q1", right: false, at: 1),
        answer("q4", right: false, at: 4),
        answer("q2", right: false, at: 2),
    ]
    #expect(ReviewQueue.pending(answers: answers) == ["q1", "q2", "q3"])
    #expect(ReviewQueue.pending(answers: answers, limit: 10) == ["q1", "q2", "q3", "q4"])
}

@MainActor
@Test func storeReportsDoneDaysAndAnswerSummaries() throws {
    let store = try UserStore(inMemory: true)
    let done = try store.session(for: nov(23))
    done.isDone = true
    _ = try store.session(for: nov(24))
    try store.save()
    #expect(try store.doneDays() == [nov(23)])

    try store.recordAnswer(questionID: "q1", version: 1, chosenIndex: 0, isCorrect: false, isReview: false,
                           at: Date(timeIntervalSince1970: 5))
    #expect(try store.answerSummaries()
        == [AnswerSummary(questionID: "q1", isCorrect: false, isReview: false, answeredAt: Date(timeIntervalSince1970: 5))])
}
