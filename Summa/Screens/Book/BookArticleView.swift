import SwiftUI

/// The whole article on one scrolling page. No steps, no quiz, no tab bar.
struct BookArticleView: View {
    @Environment(AppModel.self) private var model
    let articleID: String

    var body: some View {
        @Bindable var model = model
        let article = model.content.article(articleID)
        let hasReplies = model.content.passages(forArticle: articleID).contains { $0.kind == .reply }
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                BackLinkView(title: backTitle(article)) {
                    if !model.bookPath.isEmpty { model.bookPath.removeLast() }
                }
                Spacer()
                Button {
                    model.cycleTextSize()
                } label: {
                    Text("Aa")
                        .font(Theme.display(20))
                        .dynamicTypeSize(...DynamicTypeSize.large)
                        .foregroundStyle(Theme.green)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("textSize")
                .accessibilityLabel("Text size")
                .accessibilityValue("\(Int(model.readingSize)) points")
                BookmarkButtonView(isOn: model.bookmarks.contains(articleID), label: "Bookmark this article") {
                    model.toggleBookmark(articleID)
                }
            }
            .padding(.horizontal, 12)
            .padding(.top, 6)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let article {
                        LocationLineView(parts: model.location(of: article))
                        Text(article.title)
                            .font(Theme.display(32))
                            .padding(.top, 6)
                            .accessibilityAddTraits(.isHeader)
                    }
                    ForEach(ArticleTextView.Part.allCases, id: \.self) { part in
                        if part != .replies || hasReplies {
                            SectionLabelView(title: part.title).padding(.top, part == .objections ? 18 : 26)
                            ArticleTextView(articleID: articleID, part: part, size: model.readingSize)
                                .padding(.top, 14)
                        }
                    }
                    NeighboursView(
                        previous: model.neighbourRoute(of: article, forward: false),
                        next: model.neighbourRoute(of: article, forward: true)
                    )
                    .padding(.top, 26)
                }
                .padding(.horizontal, Theme.pagePadding)
                .padding(.top, 8)
                .padding(.bottom, 40)
            }
            .id(articleID)
        }
        .foregroundStyle(Theme.text)
        .background(Theme.eggshell.ignoresSafeArea())
        .tint(Theme.text)
        .toolbarVisibility(.hidden, for: .tabBar)
        .opensTermCards(model: model)
        .sheet(item: $model.openTerm) { term in
            TermCardView(term: term, quote: nil)
                .padding(Theme.pagePadding)
                .presentationDetents([.medium])
                .presentationBackground(Theme.eggshell)
        }
    }

    private func backTitle(_ article: Article?) -> String {
        guard let article else { return "Back" }
        guard let question = model.question(of: article) else {
            print("😡 ERROR: Article \(article.id) has no question.")
            return "Back"
        }
        return "Question \(question.number)"
    }
}
