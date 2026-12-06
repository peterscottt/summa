import SwiftUI

/// The bookmark ribbon. Filled when the place is bookmarked.
struct BookmarkButtonView: View {
    let isOn: Bool
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: isOn ? "bookmark.fill" : "bookmark")
                .resizable()
                .scaledToFit()
                .foregroundStyle(Theme.green)
                .frame(width: 13, height: 18)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("bookmarkButton")
        .accessibilityLabel(label)
        .accessibilityValue(isOn ? "On" : "Off")
    }
}
