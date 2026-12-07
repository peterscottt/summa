import SwiftUI

/// The middle of the Today screen: the question, the streak, the rose window, and the article's title with Begin.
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
                // The article's title and Begin, or Keep reading once today is done.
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
                        .buttonStyle(.glassProminent)
                        .buttonSizing(.flexible)
                        .controlSize(.large)
                        .font(Theme.display(22))
                        .tint(Theme.eggshell)
                        .foregroundStyle(Theme.green)
                        .accessibilityIdentifier("todayButton")
                        .padding(.top, 10)
                    } else {
                        Button(model.isMidSession ? "Continue" : "Begin") {
                            model.showingSession = true
                        }
                        .buttonStyle(.glassProminent)
                        .buttonSizing(.flexible)
                        .controlSize(.large)
                        .font(Theme.display(22))
                        .tint(Theme.eggshell)
                        .foregroundStyle(Theme.green)
                        .accessibilityIdentifier("todayButton")
                        .padding(.top, 10)
                    }
                }
            }
        } else {
            // Shown once every article in the treatise is read.
            VStack(spacing: 12) {
                Spacer()
                Text("Treatise on Happiness")
                    .summaLabel(color: Theme.eggshell)
                Text("Read")
                    .font(Theme.display(56))
                Text("More is coming.")
                    .font(Theme.serif(18))
                Spacer()
            }
        }
    }
}
