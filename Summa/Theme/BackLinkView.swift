import SwiftUI

/// "‹ Map" style back link used at the top of the Treatise and Concept screens.
struct BackLinkView: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: "chevron.left").resizable().scaledToFit().accessibilityHidden(true).frame(width: 7, height: 12)
                Text(title).font(Theme.serif(15, weight: .semibold))
            }
            .foregroundStyle(Theme.green)
            .frame(height: 44)
            .padding(.horizontal, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("backLink")
    }
}
