import SwiftUI

/// Done for today: the streak window and the last seven days.
struct DoneView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(spacing: 0) {
            TilePatternView(tile: 22)
                .frame(height: 22)
                .clipped()
            Spacer(minLength: 20)
            Text(headline).summaLabel(color: Theme.eggshell)
                .accessibilityIdentifier("doneHeadline")
            Text("Done")
                .font(Theme.display(46))
                .padding(.top, 10)
                .accessibilityAddTraits(.isHeader)
            StreakWindowView(count: model.streak.count)
                .frame(width: 240, height: 240)
                .padding(.top, 30)
            Text("day streak")
                .font(Theme.display(28))
                .padding(.top, 20)
            WeekRowView(days: model.streak.lastSeven)
                .padding(.top, 24)
            if model.engine.sectionFinished {
                Text("You have read the whole treatise. More is coming.")
                    .accessibilityIdentifier("sectionFinished")
                    .font(Theme.serif(16))
                    .multilineTextAlignment(.center)
                    .padding(.top, 22)
                    .padding(.horizontal, Theme.pagePadding)
            }
            Spacer(minLength: 20)
            Button("Continue") {
                model.closeSession()
            }
            .buttonStyle(.glassProminent)
            .buttonSizing(.flexible)
            .controlSize(.large)
            .font(Theme.display(22))
            .tint(Theme.eggshell)
            .foregroundStyle(Theme.green)
            .accessibilityIdentifier(AccessibilityID.primaryButton.rawValue)
            .padding(.horizontal, Theme.pagePadding)
            .padding(.bottom, 14)
        }
        .foregroundStyle(Theme.eggshell)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.green.ignoresSafeArea())
    }

    private var headline: String {
        let ids = model.engine.finishedArticleIDs
        if ids.count == 1, let article = model.content.article(ids[0]) {
            return "Article \(article.number) read"
        }
        return "\(ids.count) articles read"
    }
}
