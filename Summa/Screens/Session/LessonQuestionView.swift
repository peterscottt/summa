import SummaKit
import SwiftUI

/// One question from an article's quiz, or its feedback once a choice is made.
struct LessonQuestionView: View {
    let articleID: String
    let index: Int
    let chosen: Int?
    @Environment(AppModel.self) private var model

    var body: some View {
        let questions = model.content.quiz(forArticle: articleID)
        if questions.indices.contains(index) {
            QuizView(question: questions[index], index: index, count: questions.count, chosen: chosen)
        }
    }
}
