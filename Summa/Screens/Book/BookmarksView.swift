import SwiftUI

/// The reader's bookmarks, newest first. Nothing at all when there are none.
struct BookmarksView: View {
    @Environment(AppModel.self) private var model
    /// The height of one bookmark row. @ScaledMetric makes it grow with the reader's text size.
    @ScaledMetric private var rowHeight: CGFloat = 88

    var body: some View {
        let ids = model.bookmarks
        if !ids.isEmpty {
            SectionLabelView(title: "Bookmarks").padding(.top, 22)
            List {
                ForEach(ids, id: \.self) { id in
                    if let article = model.content.article(id) {
                        NavigationLink(value: BookRoute.article(id)) {
                            BookmarkRowView(place: model.location(of: article).joined(separator: " · "), title: article.title)
                        }
                        .buttonStyle(.plain)
                        .listRowInsets(EdgeInsets())
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .swipeActions {
                            Button("Delete", systemImage: "trash", role: .destructive) {
                                model.toggleBookmark(id)
                            }
                        }
                    } else if let question = model.content.question(id) {
                        NavigationLink(value: BookRoute.question(id)) {
                            BookmarkRowView(place: "Part \(question.partID) · Question \(question.number)", title: question.title)
                        }
                        .buttonStyle(.plain)
                        .listRowInsets(EdgeInsets())
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .swipeActions {
                            Button("Delete", systemImage: "trash", role: .destructive) {
                                model.toggleBookmark(id)
                            }
                        }
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .scrollDisabled(true)
            .lineLimit(2)
            .environment(\.defaultMinListRowHeight, rowHeight)
            // A List inside a ScrollView has no height of its own, so it is given one here.
            .frame(height: CGFloat(ids.count) * rowHeight)
        }
    }
}
