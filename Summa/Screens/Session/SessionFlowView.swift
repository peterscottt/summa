import SummaKit
import SwiftUI

/// Shows the screen for the engine's current step.
struct SessionFlowView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        Group {
            switch model.step {
            case .setup:
                SetupView()
            case let .review(index):
                ReviewQuestionView(index: index, chosen: nil)
                    .id("review-\(index)")
            case let .reviewFeedback(index, chosen):
                ReviewQuestionView(index: index, chosen: chosen)
                    .id("review-feedback-\(index)")
            case let .terms(articleID, index):
                TermCardsView(articleID: articleID, index: index)
            case let .objections(articleID):
                ReadingView(articleID: articleID, part: .objections)
                    .id("objections-\(articleID)")
            case let .answer(articleID):
                ReadingView(articleID: articleID, part: .answer)
                    .id("answer-\(articleID)")
            case let .replies(articleID):
                ReadingView(articleID: articleID, part: .replies)
                    .id("replies-\(articleID)")
            case let .quiz(articleID, index):
                LessonQuestionView(articleID: articleID, index: index, chosen: nil)
                    .id("quiz-\(articleID)-\(index)")
            case let .feedback(articleID, index, chosen):
                LessonQuestionView(articleID: articleID, index: index, chosen: chosen)
                    .id("feedback-\(articleID)-\(index)")
            case let .handoff(nextArticleID):
                HandoffView(nextArticleID: nextArticleID)
            case .done:
                DoneView()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.eggshell.ignoresSafeArea())
        .tint(Theme.text)
        .sheet(item: $model.openTerm) { term in
            TermCardView(term: term, quote: nil)
                .padding(Theme.pagePadding)
                .presentationDetents([.medium])
                .presentationBackground(Theme.eggshell)
        }
        .opensTermCards(model: model)
    }
}
