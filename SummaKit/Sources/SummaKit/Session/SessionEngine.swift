import Foundation

/// Where the reader is in today's session.
public enum SessionStep: Codable, Hashable, Sendable {
    /// Choosing minutes and writing an intention. The clock has not started.
    case setup
    /// A question missed last time, asked before the first article.
    case review(index: Int)
    /// Feedback for a review question.
    case reviewFeedback(index: Int, chosen: Int)
    case terms(articleID: String, index: Int)
    case objections(articleID: String)
    case answer(articleID: String)
    case replies(articleID: String)
    /// Waiting for the reader to pick an option.
    case quiz(articleID: String, index: Int)
    /// Showing right or wrong, the source line and the why sentence.
    case feedback(articleID: String, index: Int, chosen: Int)
    /// Between two articles, when there is still time left.
    case handoff(nextArticleID: String)
    case done
}

/// Things the engine reports so the app can save them.
public enum SessionEvent: Hashable, Sendable {
    case answered(questionID: String, version: Int, chosenIndex: Int, isCorrect: Bool)
    /// A missed question from an earlier session was answered again.
    case reviewAnswered(questionID: String, version: Int, chosenIndex: Int, isCorrect: Bool)
    case articleFinished(articleID: String, secondsSpent: Double)
    case sessionDone(unlockEarned: Bool)
}

/// The rules of a daily session, with no UI and no storage.
///
/// - The reader reads as many articles as it takes to fill their minutes.
/// - An article is never cut off: the clock is only checked after a quiz.
/// - A wrong answer never stops an article from counting.
/// - The clock counts everything inside the session. The app pauses it in the
///   background simply by not calling `tick`.
/// - After the session is done the reader may keep reading, one extra article
///   at a time. The day stays done while they do.
///
/// The engine is `Codable` so it can be saved after every step and restored
/// when the app is reopened.
public struct SessionEngine: Codable, Hashable, Sendable {
    public static let minimumMinutes = 5
    public static let maximumMinutes = 60
    public static let minuteStep = 5
    /// Rough time for an article's term cards and quiz, added when planning.
    public static let overheadMinutesPerArticle = 2.0
    public static let startingWordsPerMinute = 200.0

    public let section: String
    public private(set) var step: SessionStep = .setup
    public private(set) var minutesSet: Int = 0
    public private(set) var intention: String = ""
    public private(set) var activeSeconds: Double = 0
    /// Articles finished in this session, in order.
    public private(set) var finishedArticleIDs: [String] = []
    /// True when the session ended because the section has no lesson left.
    public private(set) var sectionFinished: Bool = false
    /// Missed questions asked at the start of this session, in order.
    public private(set) var reviewQuestionIDs: [String] = []
    private var articleStartedAt: Double = 0
    /// True once the reader has kept reading after the session was done.
    /// Optional so that sessions saved before this existed can still be read.
    private var isReadingExtra: Bool?

    public init(section: String) {
        self.section = section
    }

    // MARK: Read-only state

    public var goalSeconds: Double {
        Double(minutesSet * 60)
    }

    public var isClockRunning: Bool {
        step != .setup && step != .done
    }

    public var minutesFilled: Bool {
        step != .setup && activeSeconds >= goalSeconds
    }

    /// True once the day's session has been finished. It stays true while the
    /// reader is in an extra article.
    public var isDayDone: Bool {
        step == .done || isReadingExtra == true
    }

    /// The unlock rule: minutes filled and at least one article finished.
    public var isUnlockEarned: Bool {
        minutesFilled && !finishedArticleIDs.isEmpty
    }

    /// Whole minutes left in today's session, rounded up. Shown in the top bar.
    public var minutesLeft: Int {
        Int((max(0, goalSeconds - activeSeconds) / 60).rounded(.up))
    }

    /// A session is 5 to 60 minutes, in steps of 5.
    public static func clampMinutes(_ minutes: Int) -> Int {
        min(maximumMinutes, max(minimumMinutes, (minutes / minuteStep) * minuteStep))
    }

    /// Begin stays locked until minutes are set and an intention is typed.
    public static func canStart(minutes: Int, intention: String) -> Bool {
        minutes >= minimumMinutes
            && !intention.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// The articles a session of this length is expected to cover. A new article
    /// is started whenever time is left, so the last one may run over.
    public static func plannedArticles(
        minutes: Int,
        section: String,
        content: ContentStore,
        finishedBefore: Set<String>,
        wordsPerMinute: Double = startingWordsPerMinute
    ) -> [Article] {
        let budget = Double(clampMinutes(minutes))
        var used = 0.0
        var planned: [Article] = []
        for article in content.lessonArticles(section: section) where !finishedBefore.contains(article.id) {
            if !planned.isEmpty && used >= budget {
                break
            }
            planned.append(article)
            used += Double(article.wordCount) / wordsPerMinute + overheadMinutesPerArticle
        }
        return planned
    }

    // MARK: Actions

    /// Leave setup and begin the first unread article. Does nothing after setup,
    /// or while minutes or the intention are still missing.
    public mutating func start(
        minutes: Int,
        intention: String,
        content: ContentStore,
        finishedBefore: Set<String>,
        reviewQuestionIDs: [String] = []
    ) {
        guard step == .setup, Self.canStart(minutes: minutes, intention: intention) else { return }
        minutesSet = Self.clampMinutes(minutes)
        self.intention = intention
        guard content.nextArticle(section: section, finished: finishedBefore) != nil else {
            sectionFinished = true
            step = .done
            return
        }
        // Review never blocks the day's reading: questions that no longer exist are dropped.
        self.reviewQuestionIDs = reviewQuestionIDs.filter { content.quizQuestion($0) != nil }
        if self.reviewQuestionIDs.isEmpty {
            beginFirstArticle(content: content, finishedBefore: finishedBefore)
        } else {
            step = .review(index: 0)
        }
    }

    /// After the session is done, open the next unread article as an extra lesson.
    /// Does nothing before the session is done, or when no lesson is left.
    /// Missed questions are not asked again here; they wait for the next day.
    public mutating func keepReading(content: ContentStore, finishedBefore: Set<String>) {
        guard step == .done else { return }
        let finished = finishedBefore.union(finishedArticleIDs)
        guard let next = content.nextArticle(section: section, finished: finished) else { return }
        isReadingExtra = true
        begin(next.id, content: content)
    }

    /// Add active time. Ignored in setup and after the session is done.
    public mutating func tick(_ seconds: Double) {
        guard seconds > 0, isClockRunning else { return }
        activeSeconds += seconds
    }

    /// Move to the next step. Does nothing in setup (use `start`), on a quiz
    /// question (use `answer`), or when done.
    public mutating func advance(content: ContentStore, finishedBefore: Set<String>) -> [SessionEvent] {
        switch step {
        case .setup, .quiz, .review, .done:
            return []
        case let .reviewFeedback(index, _):
            if index + 1 < reviewQuestionIDs.count {
                step = .review(index: index + 1)
            } else {
                beginFirstArticle(content: content, finishedBefore: finishedBefore)
            }
            return []
        case let .terms(articleID, index):
            let count = content.keyTerms(forArticle: articleID).count
            step = index + 1 < count
                ? .terms(articleID: articleID, index: index + 1)
                : .objections(articleID: articleID)
            return []
        case let .objections(articleID):
            step = .answer(articleID: articleID)
            return []
        case let .answer(articleID):
            let hasReplies = content.passages(forArticle: articleID).contains { $0.kind == .reply }
            step = hasReplies
                ? .replies(articleID: articleID)
                : .quiz(articleID: articleID, index: 0)
            return []
        case let .replies(articleID):
            step = .quiz(articleID: articleID, index: 0)
            return []
        case let .feedback(articleID, index, _):
            if index + 1 < content.quiz(forArticle: articleID).count {
                step = .quiz(articleID: articleID, index: index + 1)
                return []
            }
            return finish(articleID, content: content, finishedBefore: finishedBefore)
        case let .handoff(nextArticleID):
            begin(nextArticleID, content: content)
            return []
        }
    }

    /// Answer the current quiz question. Does nothing outside a quiz question
    /// or for an option that does not exist.
    public mutating func answer(_ chosenIndex: Int, content: ContentStore) -> [SessionEvent] {
        if case let .review(index) = step {
            guard reviewQuestionIDs.indices.contains(index),
                  let question = content.quizQuestion(reviewQuestionIDs[index]),
                  question.options.indices.contains(chosenIndex)
            else { return [] }
            step = .reviewFeedback(index: index, chosen: chosenIndex)
            return [
                .reviewAnswered(
                    questionID: question.id,
                    version: question.version,
                    chosenIndex: chosenIndex,
                    isCorrect: chosenIndex == question.correctIndex
                ),
            ]
        }
        guard case let .quiz(articleID, index) = step else { return [] }
        let questions = content.quiz(forArticle: articleID)
        guard questions.indices.contains(index),
              questions[index].options.indices.contains(chosenIndex)
        else { return [] }
        let question = questions[index]
        step = .feedback(articleID: articleID, index: index, chosen: chosenIndex)
        return [
            .answered(
                questionID: question.id,
                version: question.version,
                chosenIndex: chosenIndex,
                isCorrect: chosenIndex == question.correctIndex
            ),
        ]
    }

    // MARK: Helpers

    private mutating func beginFirstArticle(content: ContentStore, finishedBefore: Set<String>) {
        if let first = content.nextArticle(section: section, finished: finishedBefore) {
            begin(first.id, content: content)
        } else {
            sectionFinished = true
            step = .done
        }
    }

    private mutating func begin(_ articleID: String, content: ContentStore) {
        articleStartedAt = activeSeconds
        step = content.keyTerms(forArticle: articleID).isEmpty
            ? .objections(articleID: articleID)
            : .terms(articleID: articleID, index: 0)
    }

    private mutating func finish(
        _ articleID: String,
        content: ContentStore,
        finishedBefore: Set<String>
    ) -> [SessionEvent] {
        finishedArticleIDs.append(articleID)
        var events: [SessionEvent] = [
            .articleFinished(articleID: articleID, secondsSpent: activeSeconds - articleStartedAt),
        ]
        let finished = finishedBefore.union(finishedArticleIDs)
        // An extra article always ends the sitting: the reader chooses each one.
        if isReadingExtra == true {
            sectionFinished = content.nextArticle(section: section, finished: finished) == nil
            step = .done
            events.append(.sessionDone(unlockEarned: isUnlockEarned))
            return events
        }
        if minutesFilled {
            step = .done
            events.append(.sessionDone(unlockEarned: isUnlockEarned))
            return events
        }
        if let next = content.nextArticle(section: section, finished: finished) {
            step = .handoff(nextArticleID: next.id)
        } else {
            sectionFinished = true
            step = .done
            events.append(.sessionDone(unlockEarned: isUnlockEarned))
        }
        return events
    }
}
