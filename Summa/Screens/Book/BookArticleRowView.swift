import SummaKit
import SwiftUI

/// One article in a question: number, title, and whether it is read or today's lesson.
struct BookArticleRowView: View {
    let article: Article
    @Environment(AppModel.self) private var model

    var body: some View {
        let isRead = model.finished.contains(article.id)
        let isToday = !isRead && !model.isDoneToday && model.currentArticle?.id == article.id
        HStack(spacing: 14) {
            Text("\(article.number)")
                .font(Theme.display(26))
                .foregroundStyle(Theme.green)
                .frame(width: 26, alignment: .leading)
            VStack(alignment: .leading, spacing: 3) {
                Text(article.title)
                    .font(Theme.serif(18, weight: isToday ? .semibold : .regular))
                    .multilineTextAlignment(.leading)
                if isRead {
                    Text("Read").font(Theme.serif(13)).foregroundStyle(Theme.quiet)
                } else if isToday {
                    Text("Today's lesson").font(Theme.serif(13, weight: .semibold)).foregroundStyle(Theme.green)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            StatusDiamondView(status: isRead ? .read : (isToday ? .inProgress : .notRead))
        }
        .padding(.vertical, 12)
        .frame(minHeight: 72)
        .overlay(alignment: .bottom) { Theme.hairline.frame(height: 1) }
        .contentShape(Rectangle())
    }
}
