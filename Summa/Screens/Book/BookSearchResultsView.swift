import SummaKit
import SwiftUI

/// What the search found: a count, then one row per article.
struct BookSearchResultsView: View {
    let query: String
    @Environment(AppModel.self) private var model

    var body: some View {
        let found = results
        Text(found.isEmpty ? "Nothing found" : (found.count == 1 ? "1 result" : "\(found.count) results"))
            .font(Theme.serif(13))
            .foregroundStyle(Theme.quiet)
            .padding(.top, 14)
            .accessibilityIdentifier("searchCount")
        ForEach(found) { result in
            if let article = model.content.article(result.articleID) {
                NavigationLink(value: BookRoute.article(article.id)) {
                    VStack(alignment: .leading, spacing: 4) {
                        LocationLineView(parts: model.location(of: article))
                        Text(article.title).font(Theme.serif(17, weight: .semibold))
                        if !result.snippet.isEmpty {
                            Text(result.snippet)
                                .font(Theme.serif(15))
                                .foregroundStyle(Theme.quiet)
                                .lineLimit(3)
                        }
                    }
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 12)
                    .overlay(alignment: .bottom) { Theme.hairline.frame(height: 1) }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var results: [BookSearchResult] {
        return BookSearch.search(query, in: model.content)
    }
}
