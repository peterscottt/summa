import SwiftUI

/// Links to the page before and after this one in the Book.
struct NeighboursView: View {
    let previous: BookTarget?
    let next: BookTarget?
    @Environment(AppModel.self) private var model

    var body: some View {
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
    }
}
