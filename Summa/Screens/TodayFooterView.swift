import SummaKit
import SwiftUI

/// The bottom of the Today screen: the article's title and Begin, or Keep reading once today is done.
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
                // An extra article that was left halfway is picked up where it stopped.
                Button(model.isMidSession ? "Continue" : "Keep reading") {
                    if model.isMidSession {
                        model.showingSession = true
                    } else {
                        model.keepReading()
                    }
                }
                .buttonStyle(MainButtonStyle(kind: .eggshell))
                .accessibilityIdentifier("todayButton")
                .padding(.top, 10)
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
