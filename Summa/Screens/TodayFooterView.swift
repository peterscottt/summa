import SummaKit
import SwiftUI

/// The bottom of the Today screen: the article's title and Begin, or "Come back tomorrow."
struct TodayFooterView: View {
    let article: Article
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(spacing: 4) {
            Text(model.isDoneToday ? "Done today · Next" : "Article \(article.number)")
                .summaLabel(color: Theme.eggshell)
                .accessibilityIdentifier("todayLabel")
            Text(article.title)
                .font(Theme.display(24))
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.7)
                .lineLimit(3)
            if model.isDoneToday {
                Text("Come back tomorrow.")
                    .font(Theme.serif(14))
                    .padding(.top, 8)
            } else {
                Button(model.isMidSession ? "Continue" : "Begin") {
                    model.showingSession = true
                }
                .buttonStyle(MainButtonStyle(kind: .eggshell))
                .accessibilityIdentifier("todayButton")
                .padding(.top, 10)
            }
        }
    }
}
