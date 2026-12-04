import Foundation
import Testing
@testable import SummaKit

// Three lesson articles. A1: 1000 words, two terms, has replies.
// A2: 400 words, one term, has replies. A3: 600 words, no terms, no replies.
// The right option is always index 1.
private func makeContent() throws -> ContentStore {
    func article(_ id: String, words: Int) -> Article {
        Article(id: id, questionID: "Q", number: 1, title: id, wordCount: words, hasLesson: true)
    }
    func passage(_ article: String, _ kind: PassageKind, order: Int) -> Passage {
        Passage(id: "\(article).\(kind.rawValue)", articleID: article, kind: kind,
                number: nil, order: order, paragraphs: ["Some text."])
    }
    func questions(_ article: String) -> [QuizQuestion] {
        QuizType.allCases.map { type in
            QuizQuestion(
                id: "\(article).\(type.rawValue)", articleID: article, type: type, prompt: "?",
                options: ["a", "b", "c"], correctIndex: 1,
                evidence: TextPointer(passageID: "\(article).answer", start: 0, end: 4),
                why: "Because.", status: .draft, checker1: nil, checker2: nil, version: 1
            )
        }
    }
    func term(_ id: String) -> Term {
        Term(id: id, latin: nil, english: id, definition: "d", example: nil, sourceQuote: nil, conceptID: nil)
    }
    let bundle = ContentBundle(
        formatVersion: 1,
        contentVersion: "test",
        parts: [Part(id: "P", title: "Part", order: 1)],
        treatises: [Treatise(id: "T", partID: "P", title: "Treatise", firstQuestion: 1, lastQuestion: 1, hasLessons: true)],
        questions: [Question(id: "Q", partID: "P", treatiseID: "T", number: 1, title: "Question", articleCount: 3)],
        articles: [article("A1", words: 1000), article("A2", words: 400), article("A3", words: 600)],
        passages: [
            passage("A1", .objection, order: 1), passage("A1", .answer, order: 2), passage("A1", .reply, order: 3),
            passage("A2", .objection, order: 1), passage("A2", .answer, order: 2), passage("A2", .reply, order: 3),
            passage("A3", .objection, order: 1), passage("A3", .answer, order: 2),
        ],
        terms: [term("t1"), term("t2")],
        termOccurrences: [],
        articleKeyTerms: [
            ArticleKeyTerms(articleID: "A1", termIDs: ["t1", "t2"]),
            ArticleKeyTerms(articleID: "A2", termIDs: ["t1"]),
        ],
        quizQuestions: questions("A1") + questions("A2") + questions("A3"),
        readingOrder: [
            ReadingOrderEntry(section: "s", order: 1, articleID: "A1"),
            ReadingOrderEntry(section: "s", order: 2, articleID: "A2"),
            ReadingOrderEntry(section: "s", order: 3, articleID: "A3"),
        ]
    )
    return try ContentStore(bundle: bundle)
}

private func started(_ minutes: Int, _ content: ContentStore, finishedBefore: Set<String> = []) -> SessionEngine {
    var engine = SessionEngine(section: "s")
    engine.start(minutes: minutes, intention: "For patience", content: content, finishedBefore: finishedBefore)
    return engine
}

/// Steps through the current article until it is finished, choosing the same option every time.
@discardableResult
private func finishArticle(
    _ engine: inout SessionEngine,
    _ content: ContentStore,
    finishedBefore: Set<String> = [],
    choose: Int = 1
) -> [SessionEvent] {
    var events: [SessionEvent] = []
    for _ in 0..<50 {
        switch engine.step {
        case .setup, .handoff, .done:
            return events
        case .quiz:
            events += engine.answer(choose, content: content)
        default:
            let new = engine.advance(content: content, finishedBefore: finishedBefore)
            events += new
            let finished = new.contains { event in
                if case .articleFinished = event { return true }
                return false
            }
            if finished { return events }
        }
    }
    return events
}

@Test func startClampsMinutesAndOpensFirstArticle() throws {
    let content = try makeContent()
    #expect(started(12, content).minutesSet == 10)
    #expect(started(90, content).minutesSet == 60)
    #expect(started(15, content).minutesSet == 15)
    let engine = started(5, content)
    #expect(engine.step == .terms(articleID: "A1", index: 0))
    #expect(engine.intention == "For patience")
}

@Test func startOnlyWorksOnce() throws {
    let content = try makeContent()
    var engine = started(5, content)
    engine.start(minutes: 30, intention: "Again", content: content, finishedBefore: [])
    #expect(engine.minutesSet == 5)
    #expect(engine.intention == "For patience")
}

@Test func anArticleWalksThroughEveryStepInOrder() throws {
    let content = try makeContent()
    var engine = started(5, content)
    #expect(engine.advance(content: content, finishedBefore: []).isEmpty)
    #expect(engine.step == .terms(articleID: "A1", index: 1))
    _ = engine.advance(content: content, finishedBefore: [])
    #expect(engine.step == .objections(articleID: "A1"))
    _ = engine.advance(content: content, finishedBefore: [])
    #expect(engine.step == .answer(articleID: "A1"))
    _ = engine.advance(content: content, finishedBefore: [])
    #expect(engine.step == .replies(articleID: "A1"))
    _ = engine.advance(content: content, finishedBefore: [])
    #expect(engine.step == .quiz(articleID: "A1", index: 0))

    // A quiz question cannot be skipped.
    #expect(engine.advance(content: content, finishedBefore: []).isEmpty)
    #expect(engine.step == .quiz(articleID: "A1", index: 0))

    #expect(engine.answer(1, content: content)
        == [.answered(questionID: "A1.says", version: 1, chosenIndex: 1, isCorrect: true)])
    #expect(engine.step == .feedback(articleID: "A1", index: 0, chosen: 1))
    _ = engine.advance(content: content, finishedBefore: [])
    #expect(engine.step == .quiz(articleID: "A1", index: 1))

    #expect(engine.answer(0, content: content)
        == [.answered(questionID: "A1.means", version: 1, chosenIndex: 0, isCorrect: false)])
    _ = engine.advance(content: content, finishedBefore: [])
    #expect(engine.answer(2, content: content)
        == [.answered(questionID: "A1.argues", version: 1, chosenIndex: 2, isCorrect: false)])

    // Time is left, so the reader is handed to the next article.
    #expect(engine.advance(content: content, finishedBefore: [])
        == [.articleFinished(articleID: "A1", secondsSpent: 0)])
    #expect(engine.step == .handoff(nextArticleID: "A2"))
    _ = engine.advance(content: content, finishedBefore: [])
    #expect(engine.step == .terms(articleID: "A2", index: 0))
}

@Test func answerIsIgnoredOutsideAQuizOrForAMissingOption() throws {
    let content = try makeContent()
    var engine = started(5, content)
    #expect(engine.answer(1, content: content).isEmpty)
    #expect(engine.step == .terms(articleID: "A1", index: 0))
    for _ in 0..<5 { _ = engine.advance(content: content, finishedBefore: []) }
    #expect(engine.step == .quiz(articleID: "A1", index: 0))
    #expect(engine.answer(7, content: content).isEmpty)
    #expect(engine.answer(-1, content: content).isEmpty)
    #expect(engine.step == .quiz(articleID: "A1", index: 0))
}

@Test func wrongAnswersDoNotStopTheArticleFromCounting() throws {
    let content = try makeContent()
    var engine = started(5, content)
    let events = finishArticle(&engine, content, choose: 0)
    #expect(events.contains(.articleFinished(articleID: "A1", secondsSpent: 0)))
    #expect(engine.finishedArticleIDs == ["A1"])
}

@Test func anArticleIsNeverCutOffWhenTimeRunsOut() throws {
    let content = try makeContent()
    var engine = started(5, content)
    engine.tick(400)
    // Minutes are used up, but the reader is still mid-article and nothing is unlocked yet.
    #expect(engine.step == .terms(articleID: "A1", index: 0))
    #expect(engine.minutesLeft == 0)
    #expect(engine.minutesFilled)
    #expect(engine.isUnlockEarned == false)

    let events = finishArticle(&engine, content)
    #expect(events.suffix(2) == [
        .articleFinished(articleID: "A1", secondsSpent: 400),
        .sessionDone(unlockEarned: true),
    ])
    #expect(engine.step == .done)
    #expect(engine.isUnlockEarned)
    #expect(engine.sectionFinished == false)
}

@Test func unlockIsEarnedTheMomentMinutesFillAfterOneArticle() throws {
    let content = try makeContent()
    var engine = started(10, content)
    engine.tick(200)
    finishArticle(&engine, content)
    #expect(engine.step == .handoff(nextArticleID: "A2"))
    #expect(engine.isUnlockEarned == false)

    _ = engine.advance(content: content, finishedBefore: [])
    engine.tick(500)
    // 700 seconds of a 600 second goal, one article done, second in progress.
    #expect(engine.isUnlockEarned)
    #expect(engine.step == .terms(articleID: "A2", index: 0))

    let events = finishArticle(&engine, content)
    #expect(events.suffix(2) == [
        .articleFinished(articleID: "A2", secondsSpent: 500),
        .sessionDone(unlockEarned: true),
    ])
    #expect(engine.finishedArticleIDs == ["A1", "A2"])
}

@Test func clockOnlyRunsInsideTheSession() throws {
    let content = try makeContent()
    var engine = SessionEngine(section: "s")
    engine.tick(60)
    #expect(engine.activeSeconds == 0)
    #expect(engine.isClockRunning == false)

    engine.start(minutes: 5, intention: "For patience", content: content, finishedBefore: [])
    engine.tick(-5)
    #expect(engine.activeSeconds == 0)
    engine.tick(300)
    finishArticle(&engine, content)
    #expect(engine.step == .done)
    engine.tick(60)
    #expect(engine.activeSeconds == 300)
}

@Test func minutesLeftRoundsUp() throws {
    let content = try makeContent()
    var engine = started(5, content)
    #expect(engine.minutesLeft == 5)
    engine.tick(1)
    #expect(engine.minutesLeft == 5)
    engine.tick(240)
    #expect(engine.minutesLeft == 1)
    engine.tick(59)
    #expect(engine.minutesLeft == 0)
}

@Test func stepsWithNothingToShowAreSkipped() throws {
    let content = try makeContent()
    var engine = started(5, content, finishedBefore: ["A1", "A2"])
    // A3 has no term cards and no replies.
    #expect(engine.step == .objections(articleID: "A3"))
    _ = engine.advance(content: content, finishedBefore: ["A1", "A2"])
    #expect(engine.step == .answer(articleID: "A3"))
    _ = engine.advance(content: content, finishedBefore: ["A1", "A2"])
    #expect(engine.step == .quiz(articleID: "A3", index: 0))
}

@Test func sessionEndsWhenTheSectionRunsOut() throws {
    let content = try makeContent()
    var engine = started(15, content, finishedBefore: ["A1", "A2"])
    engine.tick(120)
    let events = finishArticle(&engine, content, finishedBefore: ["A1", "A2"])
    #expect(events.suffix(2) == [
        .articleFinished(articleID: "A3", secondsSpent: 120),
        .sessionDone(unlockEarned: false),
    ])
    #expect(engine.step == .done)
    #expect(engine.sectionFinished)
    #expect(engine.isUnlockEarned == false)
}

@Test func startingWithNothingLeftGoesStraightToDone() throws {
    let content = try makeContent()
    let engine = started(5, content, finishedBefore: ["A1", "A2", "A3"])
    #expect(engine.step == .done)
    #expect(engine.sectionFinished)
    #expect(engine.isClockRunning == false)
    #expect(engine.finishedArticleIDs.isEmpty)
}

@Test func engineSurvivesBeingSavedAndRestored() throws {
    let content = try makeContent()
    var engine = started(10, content)
    engine.tick(95.5)
    for _ in 0..<5 { _ = engine.advance(content: content, finishedBefore: []) }
    _ = engine.answer(1, content: content)
    #expect(engine.step == .feedback(articleID: "A1", index: 0, chosen: 1))

    let data = try JSONEncoder().encode(engine)
    var restored = try JSONDecoder().decode(SessionEngine.self, from: data)
    #expect(restored == engine)
    _ = restored.advance(content: content, finishedBefore: [])
    #expect(restored.step == .quiz(articleID: "A1", index: 1))
    #expect(restored.activeSeconds == 95.5)
}

@Test func plannedArticlesFillTheMinutes() throws {
    let content = try makeContent()
    func planned(_ minutes: Int, _ finished: Set<String> = []) -> [String] {
        SessionEngine.plannedArticles(minutes: minutes, section: "s", content: content, finishedBefore: finished)
            .map(\.id)
    }
    // At 200 words a minute plus 2 minutes for cards and quiz: A1 is 7 minutes, A2 is 4, A3 is 5.
    #expect(planned(5) == ["A1"])
    #expect(planned(10) == ["A1", "A2"])
    #expect(planned(15) == ["A1", "A2", "A3"])
    #expect(planned(5, ["A1"]) == ["A2", "A3"])
    #expect(planned(5, ["A1", "A2", "A3"]).isEmpty)
}

@Test func beginStaysLockedUntilMinutesAndIntentionAreSet() throws {
    let content = try makeContent()
    var engine = SessionEngine(section: "s")
    engine.start(minutes: 0, intention: "For patience", content: content, finishedBefore: [])
    #expect(engine.step == .setup)
    engine.start(minutes: 10, intention: "   ", content: content, finishedBefore: [])
    #expect(engine.step == .setup)
    #expect(SessionEngine.canStart(minutes: 5, intention: "For patience"))
    engine.start(minutes: 10, intention: "For patience", content: content, finishedBefore: [])
    #expect(engine.step == .terms(articleID: "A1", index: 0))
}

// MARK: Review of missed questions

private func startedWithReview(_ ids: [String], _ content: ContentStore, finishedBefore: Set<String> = []) -> SessionEngine {
    var engine = SessionEngine(section: "s")
    engine.start(minutes: 10, intention: "For patience", content: content,
                 finishedBefore: finishedBefore, reviewQuestionIDs: ids)
    return engine
}

@Test func missedQuestionsAreAskedBeforeTheFirstArticle() throws {
    let content = try makeContent()
    var engine = startedWithReview(["A1.means", "A2.says"], content)
    #expect(engine.step == .review(index: 0))
    #expect(engine.reviewQuestionIDs == ["A1.means", "A2.says"])

    // A review question cannot be skipped.
    #expect(engine.advance(content: content, finishedBefore: []).isEmpty)
    #expect(engine.step == .review(index: 0))

    #expect(engine.answer(1, content: content)
        == [.reviewAnswered(questionID: "A1.means", version: 1, chosenIndex: 1, isCorrect: true)])
    #expect(engine.step == .reviewFeedback(index: 0, chosen: 1))
    _ = engine.advance(content: content, finishedBefore: [])
    #expect(engine.step == .review(index: 1))

    // A wrong review answer does not block anything.
    #expect(engine.answer(0, content: content)
        == [.reviewAnswered(questionID: "A2.says", version: 1, chosenIndex: 0, isCorrect: false)])
    _ = engine.advance(content: content, finishedBefore: [])
    #expect(engine.step == .terms(articleID: "A1", index: 0))
}

@Test func reviewAnswerIgnoresAMissingOption() throws {
    let content = try makeContent()
    var engine = startedWithReview(["A1.means"], content)
    #expect(engine.answer(9, content: content).isEmpty)
    #expect(engine.step == .review(index: 0))
}

@Test func unknownReviewQuestionsAreDropped() throws {
    let content = try makeContent()
    let engine = startedWithReview(["nope"], content)
    #expect(engine.reviewQuestionIDs.isEmpty)
    #expect(engine.step == .terms(articleID: "A1", index: 0))
}

@Test func theClockRunsDuringReviewAndTheArticleStillCounts() throws {
    let content = try makeContent()
    var engine = startedWithReview(["A1.says"], content)
    engine.tick(30)
    #expect(engine.activeSeconds == 30)
    _ = engine.answer(1, content: content)
    _ = engine.advance(content: content, finishedBefore: [])
    engine.tick(600)
    let events = finishArticle(&engine, content)
    // The article's own time starts when the article starts, not when review started.
    #expect(events.suffix(2) == [
        .articleFinished(articleID: "A1", secondsSpent: 600),
        .sessionDone(unlockEarned: true),
    ])
}

@Test func reviewIsSkippedWhenNoLessonIsLeft() throws {
    let content = try makeContent()
    let engine = startedWithReview(["A1.says"], content, finishedBefore: ["A1", "A2", "A3"])
    #expect(engine.step == .done)
    #expect(engine.sectionFinished)
    #expect(engine.reviewQuestionIDs.isEmpty)
}

@Test func quizQuestionLookupSkipsRetiredAndUnknown() throws {
    let content = try makeContent()
    #expect(content.quizQuestion("A1.says")?.articleID == "A1")
    #expect(content.quizQuestion("nope") == nil)
}

// MARK: Keep reading after the session is done

/// A 5-minute session whose first article used up the minutes.
private func doneAfterOneArticle(_ content: ContentStore) -> SessionEngine {
    var engine = started(5, content)
    engine.tick(300)
    finishArticle(&engine, content)
    return engine
}

@Test func keepReadingOpensTheNextArticleAndTheDayStaysDone() throws {
    let content = try makeContent()
    var engine = doneAfterOneArticle(content)
    #expect(engine.step == .done)
    #expect(engine.isDayDone)

    engine.keepReading(content: content, finishedBefore: ["A1"])
    #expect(engine.step == .terms(articleID: "A2", index: 0))
    #expect(engine.isDayDone)
    #expect(engine.isClockRunning)
    // The minutes and the intention are the ones set at the start of the day.
    #expect(engine.minutesSet == 5)
    #expect(engine.intention == "For patience")
}

@Test func anExtraArticleCountsAndEndsAfterOneArticle() throws {
    let content = try makeContent()
    var engine = doneAfterOneArticle(content)
    engine.keepReading(content: content, finishedBefore: ["A1"])
    engine.tick(120)
    let events = finishArticle(&engine, content, finishedBefore: ["A1"])
    #expect(events.suffix(2) == [
        .articleFinished(articleID: "A2", secondsSpent: 120),
        .sessionDone(unlockEarned: true),
    ])
    #expect(engine.step == .done)
    #expect(engine.finishedArticleIDs == ["A1", "A2"])
    #expect(engine.activeSeconds == 420)
    #expect(!engine.sectionFinished)
}

@Test func keepReadingDoesNothingBeforeTheSessionIsDone() throws {
    let content = try makeContent()
    var engine = SessionEngine(section: "s")
    engine.keepReading(content: content, finishedBefore: [])
    #expect(engine.step == .setup)
    #expect(!engine.isDayDone)

    engine = started(60, content)
    engine.keepReading(content: content, finishedBefore: [])
    #expect(engine.step == .terms(articleID: "A1", index: 0))
    #expect(!engine.isDayDone)
}

@Test func keepReadingToTheLastArticleFinishesTheSection() throws {
    let content = try makeContent()
    var engine = doneAfterOneArticle(content)
    engine.keepReading(content: content, finishedBefore: ["A1"])
    finishArticle(&engine, content, finishedBefore: ["A1"])
    engine.keepReading(content: content, finishedBefore: ["A1", "A2"])
    #expect(engine.step == .objections(articleID: "A3"))
    finishArticle(&engine, content, finishedBefore: ["A1", "A2"])
    #expect(engine.step == .done)
    #expect(engine.sectionFinished)

    // Nothing is left, so the button would do nothing.
    engine.keepReading(content: content, finishedBefore: ["A1", "A2", "A3"])
    #expect(engine.step == .done)
}

@Test func anExtraArticleSurvivesSavingAndASessionSavedBeforeThisStillReads() throws {
    let content = try makeContent()
    // A done session that never kept reading is saved exactly as it was before this existed.
    let done = doneAfterOneArticle(content)
    let oldData = try JSONEncoder().encode(done)
    #expect(!String(decoding: oldData, as: UTF8.self).contains("isReadingExtra"))
    var engine = try JSONDecoder().decode(SessionEngine.self, from: oldData)
    #expect(engine.isDayDone)

    engine.keepReading(content: content, finishedBefore: ["A1"])
    let restored = try JSONDecoder().decode(SessionEngine.self, from: JSONEncoder().encode(engine))
    #expect(restored == engine)
    #expect(restored.isDayDone)
    #expect(restored.step == .terms(articleID: "A2", index: 0))
}
