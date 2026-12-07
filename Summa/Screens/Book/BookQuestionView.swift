import SwiftUI

struct BookQuestionView: View {
    @Environment(AppModel.self) private var model
    let questionID: String

    var body: some View {
        let question = model.content.question(questionID)
        let articles = model.content.articles(inQuestion: questionID)
        VStack(spacing: 0) {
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
                            model.bookPath.append(.article(article.id))
                        } label: {
                            BookArticleRowView(article: article)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("article-\(article.id)")
                    }
                    NeighboursView(
                        previous: model.neighbourTarget(of: question, forward: false),
                        next: model.neighbourTarget(of: question, forward: true)
                    )
                    .padding(.top, 14)
                }
                .padding(.horizontal, Theme.pagePadding)
                .padding(.top, 12)
                .padding(.bottom, 12)
            }
        }
        .foregroundStyle(Theme.text)
        .background(Theme.eggshell.ignoresSafeArea())
        .navigationTitle(barTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                BookmarkButtonView(isOn: model.bookmarks.contains(questionID), label: "Bookmark this question") {
                    model.toggleBookmark(questionID)
                }
            }
        }
    }

    /// The short title in the bar at the top, such as "Question 2".
    private var barTitle: String {
        guard let question = model.content.question(questionID) else {
            return ""
        }
        return "Question \(question.number)"
    }
}
