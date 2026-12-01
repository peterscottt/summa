import SummaKit
import SwiftUI

/// The middle of the Today screen: the question, the streak, the rose window and the footer.
struct TodayContentView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        if let article = model.currentArticle, let question = model.question(of: article) {
            VStack(spacing: 0) {
                Text("Summa · Part \(question.partID) · Question \(question.number)")
                    .summaLabel(color: Theme.eggshell)
                Text(question.title)
                    .font(Theme.display(56))
                    .lineSpacing(-6)
                    .minimumScaleFactor(0.6)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .multilineTextAlignment(.leading)
                    .padding(.top, 12)
                    .accessibilityAddTraits(.isHeader)
                if model.streak.count > 0 {
                    HStack(spacing: 10) {
                        Rectangle().frame(width: 22, height: 1)
                        Text("\(model.streak.count)-day streak")
                            .font(Theme.serif(14, weight: .semibold))
                        Rectangle().frame(width: 22, height: 1)
                    }
                    .padding(.top, 14)
                }
                RoseWindowView(
                    count: question.articleCount,
                    read: model.finishedNumbers(in: question),
                    today: model.isDoneToday ? nil : article.number
                )
                .frame(maxWidth: 230)
                .padding(.top, 16)
                Spacer(minLength: 12)
                TodayFooterView(article: article)
            }
        } else {
            SectionFinishedView()
        }
    }
}
