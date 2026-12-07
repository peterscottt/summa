import SwiftUI

/// One quiz question. Before an answer is checked it shows three choices.
/// After, it shows right or wrong, the source line and one sentence of why.
struct QuizView: View {
    @Environment(AppModel.self) private var model
    let question: QuizQuestion
    /// Zero-based position among the questions being asked, and how many there are.
    let index: Int
    let count: Int
    /// The option the reader checked, once they have.
    let chosen: Int?
    /// True for a question missed in an earlier session, asked again before reading.
    var isReview = false

    @State private var selected: Int?

    var body: some View {
        VStack(spacing: 0) {
            LessonHeaderView(onClose: model.closeSession)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if chosen == nil, let article = model.content.article(question.articleID) {
                        LocationLineView(parts: model.location(of: article))
                            .padding(.bottom, 18)
                    }
                    SectionLabelView(title: isReview ? "From last time" : "Quiz", trailing: "\(index + 1) of \(count)")
                        .accessibilityIdentifier("quizLabel")
                    Text(question.prompt)
                        .font(Theme.display(chosen == nil ? 30 : 26))
                        .lineSpacing(2)
                        .padding(.top, 20)
                        .accessibilityAddTraits(.isHeader)
                    if let chosen {
                        QuizFeedbackView(question: question, chosen: chosen)
                    } else {
                        QuizChoicesView(question: question, selected: $selected)
                    }
                }
                .padding(.horizontal, Theme.pagePadding)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            VStack(spacing: 0) {
                ProgressLineView(
                    value: (Double(index) + (chosen == nil ? 0.1 : 1)) / Double(max(1, count)),
                    label: isReview ? "Review progress" : "Quiz progress"
                )
                Group {
                    if chosen == nil {
                        Button("Check") {
                            if let selected { model.answer(selected) }
                        }
                        .disabled(selected == nil)
                    } else {
                        Button {
                            model.advance()
                        } label: {
                            ArrowLabelView(title: index + 1 < count ? "Next" : (isReview ? "Start reading" : "Finish"))
                        }
                    }
                }
                .buttonStyle(.glassProminent)
                .buttonSizing(.flexible)
                .controlSize(.large)
                .font(Theme.display(22))
                .tint(Theme.green)
                .foregroundStyle(Theme.eggshell)
                .accessibilityIdentifier(AccessibilityID.primaryButton.rawValue)
                .padding(.top, 18)
                .padding(.horizontal, Theme.pagePadding)
                .padding(.bottom, 14)
            }
            .background(Theme.eggshell)
        }
        .foregroundStyle(Theme.text)
    }
}
