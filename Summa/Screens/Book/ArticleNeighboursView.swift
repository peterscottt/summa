import SummaKit
import SwiftUI

/// Links to the article before and after this one, or on to the next question.
struct ArticleNeighboursView: View {
    let article: Article?
    @Environment(AppModel.self) private var model

    var body: some View {
        let previous = model.neighbourRoute(of: article, forward: false)
        let next = model.neighbourRoute(of: article, forward: true)
        HStack {
            if let previous {
                Button {
                    model.goInBook(to: previous)
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "chevron.left").resizable().scaledToFit().accessibilityHidden(true).frame(width: 7, height: 12)
                        Text(previous.label)
                    }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .accessibilityIdentifier(AccessibilityID.bookPrevious.rawValue)
            }
            Spacer()
            if let next {
                Button {
                    model.goInBook(to: next)
                } label: {
                    HStack(spacing: 8) {
                        Text(next.label)
                        Image(systemName: "chevron.right").resizable().scaledToFit().accessibilityHidden(true).frame(width: 7, height: 12)
                    }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .accessibilityIdentifier(AccessibilityID.bookNext.rawValue)
            }
        }
        .buttonStyle(.plain)
        .font(Theme.serif(14, weight: .semibold))
        .foregroundStyle(Theme.green)
        .padding(.top, 26)
    }
}
