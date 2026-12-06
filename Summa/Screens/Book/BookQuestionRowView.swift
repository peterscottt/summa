import SummaKit
import SwiftUI

/// One question in a part: number, title, how much is read, and its status.
struct BookQuestionRowView: View {
    let question: Question
    @Environment(AppModel.self) private var model

    var body: some View {
        let read = model.finishedNumbers(in: question).count
        let status = model.status(of: question)
        HStack(spacing: 12) {
            Text("\(question.number)")
                .font(Theme.display(20))
                .foregroundStyle(Theme.green)
                .frame(width: 26, alignment: .leading)
            Text(question.title)
                .font(Theme.serif(17, weight: status == .inProgress ? .semibold : .regular))
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(read > 0 ? "\(read) of \(question.articleCount)" : "\(question.articleCount) articles")
                .font(Theme.serif(13))
                .foregroundStyle(Theme.quiet)
            StatusDiamondView(status: status)
        }
        .padding(.vertical, 8)
        .frame(minHeight: 50)
        .overlay(alignment: .bottom) { Theme.hairline.frame(height: 1) }
        .contentShape(Rectangle())
    }
}
