import SummaKit
import SwiftUI

/// After checking: right or wrong, every option marked, the source line, and why.
struct QuizFeedbackView: View {
    let question: QuizQuestion
    let chosen: Int
    @Environment(AppModel.self) private var model

    var body: some View {
        let wasRight = chosen == question.correctIndex
        HStack(spacing: 8) {
            Group {
                if wasRight {
                    Image(systemName: "checkmark").resizable().scaledToFit().accessibilityHidden(true).foregroundStyle(Theme.green)
                } else {
                    Image(systemName: "xmark").resizable().scaledToFit().accessibilityHidden(true).foregroundStyle(Theme.text)
                }
            }
            .frame(width: 14, height: 12)
            Text(wasRight ? "Right" : "Not quite")
                .accessibilityIdentifier("verdict")
                .font(Theme.serif(15, weight: .semibold))
                .foregroundStyle(wasRight ? Theme.green : Theme.text)
        }
        .padding(.top, 14)

        VStack(spacing: 10) {
            ForEach(0..<question.options.count, id: \.self) { optionIndex in
                let option = question.options[optionIndex]
                if optionIndex == question.correctIndex {
                    AnswerRowView(option: option, label: wasRight ? nil : "Right answer", style: .right)
                } else if optionIndex == chosen {
                    AnswerRowView(option: option, label: "Your answer", style: .picked)
                } else {
                    AnswerRowView(option: option, label: nil, style: .other)
                }
            }
        }
        .padding(.top, 14)

        if let evidence = model.quoteText(at: question.evidence) {
            PullQuoteView(
                text: LessonText.quote("\u{201C}\(evidence)\u{201D}"),
                source: model.content.bundle.passages.first { $0.id == question.evidence.passageID }?.displayName
            )
            .accessibilityIdentifier("evidence")
            .padding(.top, 20)
        }
        Text(question.why)
            .accessibilityIdentifier("why")
            .font(Theme.serif(17))
            .lineSpacing(5)
            .padding(.top, 14)
    }
}
