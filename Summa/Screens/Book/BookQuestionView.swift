import SummaKit
import SwiftUI

struct BookQuestionView: View {
    @Environment(AppModel.self) private var model
    let questionID: String
    /// True while a sideways drag is in progress, so it does not also open the row under the finger.
    @State private var swiping = false

    var body: some View {
        let question = model.content.question(questionID)
        let articles = model.content.articles(inQuestion: questionID)
        VStack(spacing: 0) {
            HStack {
                BackLinkView(title: "Contents") { model.bookPath.removeAll() }
                Spacer()
                BookmarkButtonView(isOn: model.bookmarks.contains(questionID), label: "Bookmark this question") {
                    model.toggleBookmark(questionID)
                }
            }
            .padding(.horizontal, 12)
            .padding(.top, 6)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let question {
                        LocationLineView(parts: ["Part \(question.partID)", "Question \(question.number)"])
                        Text(question.title)
                            .font(Theme.display(38))
                            .padding(.top, 8)
                            .accessibilityAddTraits(.isHeader)
                        let read = model.finishedNumbers(in: question).count
                        Text("\(articles.count) articles · \(read) read")
                            .font(Theme.serif(14))
                            .foregroundStyle(Theme.quiet)
                            .padding(.top, 8)
                    }
                    SectionLabelView(title: "Articles").padding(.top, 22)
                    ForEach(articles) { article in
                        Button {
                            if !swiping { model.bookPath.append(.article(article.id)) }
                        } label: {
                            BookArticleRowView(article: article)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("article-\(article.id)")
                    }
                    QuestionNeighboursView(question: question)
                }
                .padding(.horizontal, Theme.pagePadding)
                .padding(.top, 12)
                .padding(.bottom, 12)
            }
            .sidewaysSwipe(
                left: { goToNeighbour(question, forward: true) },
                right: { goToNeighbour(question, forward: false) },
                isSwiping: $swiping
            )
            SummaTabBarView()
        }
        .foregroundStyle(Theme.text)
        .background(Theme.eggshell.ignoresSafeArea())
    }

    private func goToNeighbour(_ question: Question?, forward: Bool) {
        if let target = model.neighbourQuestion(of: question, forward: forward) {
            model.bookPath = [.question(target.id)]
        }
    }
}
