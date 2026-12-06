import SwiftUI

/// The reader's bookmarks, newest first. Nothing at all when there are none.
struct BookmarksView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        let ids = model.bookmarks
        if !ids.isEmpty {
            SectionLabelView(title: "Bookmarks").padding(.top, 22)
            ForEach(ids, id: \.self) { id in
                if let article = model.content.article(id) {
                    NavigationLink(value: BookRoute.article(id)) {
                        BookmarkRowView(place: model.location(of: article).joined(separator: " · "), title: article.title)
                    }
                    .buttonStyle(.plain)
                } else if let question = model.content.question(id) {
                    NavigationLink(value: BookRoute.question(id)) {
                        BookmarkRowView(place: "Part \(question.partID) · Question \(question.number)", title: question.title)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}
