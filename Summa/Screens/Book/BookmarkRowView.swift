import SwiftUI

/// One bookmark: where it is, then its title.
struct BookmarkRowView: View {
    let place: String
    let title: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(place).font(Theme.serif(13)).foregroundStyle(Theme.quiet)
            Text(title).font(Theme.serif(17)).multilineTextAlignment(.leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 10)
        .overlay(alignment: .bottom) { Theme.hairline.frame(height: 1) }
        .contentShape(Rectangle())
    }
}

#Preview {
    VStack(spacing: 0) {
        BookmarkRowView(place: "Part I, Question 2, Article 3", title: "Whether God exists?")
        BookmarkRowView(place: "Part I-II, Question 1, Article 1", title: "Whether it belongs to man to act for an end?")
    }
    .padding()
}
