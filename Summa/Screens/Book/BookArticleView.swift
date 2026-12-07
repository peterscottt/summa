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
        .navigationTitle(barTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Text size, \(Int(model.readingSize)) points", systemImage: "textformat.size") {
                    model.cycleTextSize()
                }
                .accessibilityIdentifier("textSize")
            }
            ToolbarItem(placement: .topBarTrailing) {
                BookmarkButtonView(isOn: model.bookmarks.contains(articleID), label: "Bookmark this article") {
                    model.toggleBookmark(articleID)
                }
            }
        }
        .opensTermCards(model: model)
        .sheet(item: $model.openTerm) { term in
            TermCardView(term: term, quote: nil)
                .padding(Theme.pagePadding)
                .presentationDetents([.medium])
                .presentationBackground(Theme.eggshell)
        }
    }

    /// The short title in the bar at the top, such as "Article 3".
    private var barTitle: String {
        guard let article = model.content.article(articleID) else {
            return ""
        }
        return "Article \(article.number)"
    }
}
