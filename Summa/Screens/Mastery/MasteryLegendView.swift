import SwiftUI

/// What each diamond on the tree means.
struct MasteryLegendView: View {
    var body: some View {
        HStack {
            MasteryLegendItemView(title: "Mastered", level: .mastered)
            Spacer()
            MasteryLegendItemView(title: "Learning", level: .learning)
            Spacer()
            MasteryLegendItemView(title: "Met", level: .met)
            Spacer()
            MasteryLegendItemView(title: "Locked", level: .locked)
        }
        .font(Theme.serif(12))
        .accessibilityHidden(true)
    }
}
