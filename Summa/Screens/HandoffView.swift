import SwiftUI

/// Between two articles, when there is still time left today.
struct HandoffView: View {
    @Environment(AppModel.self) private var model
    let nextArticleID: String

    var body: some View {
        let next = model.content.article(nextArticleID)
        let done = model.engine.finishedArticleIDs.count
        VStack(spacing: 0) {
            LessonHeaderView(onClose: model.closeSession)
            Spacer()
            VStack(alignment: .leading, spacing: 0) {
                Text(done == 1 ? "1 article read" : "\(done) articles read")
                    .summaLabel()
                    .accessibilityIdentifier("handoffCount")
                Text("Next")
                    .font(Theme.display(46))
                    .padding(.top, 10)
                    .accessibilityAddTraits(.isHeader)
                if let next {
                    LocationLineView(parts: model.location(of: next)).padding(.top, 28)
                    Text(next.title)
                        .font(Theme.display(28))
                        .padding(.top, 6)
                }
                Text(model.engine.minutesLeft == 1
                    ? "1 minute left today."
                    : "\(model.engine.minutesLeft) minutes left today.")
                    .font(Theme.serif(17))
                    .foregroundStyle(Theme.quiet)
                    .padding(.top, 16)
                    .accessibilityIdentifier("handoffMinutes")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Theme.pagePadding)
            Spacer()
            Spacer()
            Button {
                model.advance()
            } label: {
                ArrowLabelView(title: "Next article")
            }
            .buttonStyle(.glassProminent)
            .buttonSizing(.flexible)
            .controlSize(.large)
            .font(Theme.display(22))
            .tint(Theme.green)
            .foregroundStyle(Theme.eggshell)
            .accessibilityIdentifier(AccessibilityID.primaryButton.rawValue)
            .padding(.horizontal, Theme.pagePadding)
            .padding(.bottom, 14)
        }
        .foregroundStyle(Theme.text)
    }
}
