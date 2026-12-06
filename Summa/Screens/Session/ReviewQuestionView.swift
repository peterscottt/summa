import SummaKit
import SwiftUI

/// One missed question brought back for review, or its feedback.
struct ReviewQuestionView: View {
    let index: Int
    let chosen: Int?
    @Environment(AppModel.self) private var model

    var body: some View {
        let ids = model.engine.reviewQuestionIDs
        if ids.indices.contains(index), let question = model.content.quizQuestion(ids[index]) {
            QuizView(question: question, index: index, count: ids.count, chosen: chosen, isReview: true)
        }
    }
}
