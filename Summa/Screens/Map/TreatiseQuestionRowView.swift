import SummaKit
import SwiftUI

/// One question in the treatise list: number, title, how much is read, and its status.
struct TreatiseQuestionRowView: View {
    let question: Question
    let isToday: Bool
    @Environment(AppModel.self) private var model

    var body: some View {
        let read = model.finishedNumbers(in: question).count
        HStack(spacing: 12) {
            Text("\(question.number)")
                .font(Theme.display(22))
                .foregroundStyle(Theme.green)
                .frame(width: 28, alignment: .leading)
            VStack(alignment: .leading, spacing: 2) {
                Text(question.title)
                    .font(Theme.serif(17, weight: isToday ? .semibold : .regular))
                    .multilineTextAlignment(.leading)
                if isToday {
                    Text(model.isDoneToday ? "Next" : "Today")
                        .font(Theme.serif(13, weight: .semibold))
                        .foregroundStyle(Theme.green)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Text(read > 0 ? "\(read) of \(question.articleCount)" : "\(question.articleCount) articles")
                .font(Theme.serif(13))
                .foregroundStyle(Theme.quiet)
            StatusDiamondView(status: model.status(of: question))
        }
        .padding(.vertical, 8)
        .frame(minHeight: isToday ? 64 : 52)
        .overlay(alignment: .bottom) { Theme.hairline.frame(height: 1) }
        .contentShape(Rectangle())
    }
}
