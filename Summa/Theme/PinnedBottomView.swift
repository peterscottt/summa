import SwiftUI

/// The pinned bottom of lesson and quiz screens: a progress line, then buttons.
struct PinnedBottomView<Content: View>: View {
    let progress: Double
    let progressLabel: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: 0) {
            ProgressLineView(value: progress, label: progressLabel)
            content
                .padding(.horizontal, Theme.pagePadding)
                .padding(.bottom, 14)
        }
        .background(Theme.eggshell)
    }
}
