import Foundation

/// One saved quiz answer, reduced to what the review queue needs.
public struct AnswerSummary: Hashable, Sendable {
    public var questionID: String
    public var isCorrect: Bool
    public var isReview: Bool
    public var answeredAt: Date

    public init(questionID: String, isCorrect: Bool, isReview: Bool, answeredAt: Date) {
        self.questionID = questionID
        self.isCorrect = isCorrect
        self.isReview = isReview
        self.answeredAt = answeredAt
    }
}

/// Missed questions come back at the start of the next session.
///
/// - Answered right in review, a question leaves the queue.
/// - Answered wrong in review, it returns once more, then leaves.
/// - At most three are asked per session, oldest miss first.
public enum ReviewQueue {
    public static let maxPerSession = 3
    public static let maxReviewAttempts = 2

    public static func pending(answers: [AnswerSummary], limit: Int = maxPerSession) -> [String] {
        struct State {
            var latestWrong = false
            var reviewsSinceLesson = 0
            var missedAt = Date.distantPast
        }
        var states: [String: State] = [:]
        for answer in answers.sorted(by: { $0.answeredAt < $1.answeredAt }) {
            var state = states[answer.questionID] ?? State()
            if answer.isReview {
                state.reviewsSinceLesson += 1
            } else {
                state.reviewsSinceLesson = 0
            }
            if !answer.isCorrect && !state.latestWrong {
                state.missedAt = answer.answeredAt
            }
            state.latestWrong = !answer.isCorrect
            states[answer.questionID] = state
        }
        // Oldest miss first; questions missed at the same moment go in id order.
        let ordered = states.sorted { ($0.value.missedAt, $0.key) < ($1.value.missedAt, $1.key) }
        // Keep the ones still owed a review, and stop once there are enough.
        var questionIDs: [String] = []
        for entry in ordered {
            if questionIDs.count >= limit {
                break
            }
            if entry.value.latestWrong && entry.value.reviewsSinceLesson < maxReviewAttempts {
                questionIDs.append(entry.key)
            }
        }
        return questionIDs
    }
}
