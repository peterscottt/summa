import SwiftUI

/// The bookmark button in the bar at the top of a Book page. Filled when the place is bookmarked.
struct BookmarkButtonView: View {
    let isOn: Bool
    let label: String
    let action: () -> Void

    var body: some View {
        // The title says what a tap will do, so VoiceOver can tell the two states apart.
        Button(isOn ? "Remove bookmark" : label, systemImage: isOn ? "bookmark.fill" : "bookmark") {
            action()
        }
        .accessibilityIdentifier("bookmarkButton")
    }
}
