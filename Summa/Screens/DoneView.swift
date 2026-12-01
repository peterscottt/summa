import SummaKit
import SwiftUI

/// Between two articles, when there is still time left today.
struct HandoffView: View {
    @Environment(AppModel.self) private var model
    let nextArticleID: String

    var body: some View {
        let next = model.content.article(nextArticleID)
        let done = model.engine.finishedArticleIDs.count
        VStack(spacing: 0) {
            LessonHeaderView(minutesLeft: model.engine.minutesLeft, onClose: model.closeSession) { EmptyView() }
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
            .buttonStyle(MainButtonStyle())
            .accessibilityIdentifier(AccessibilityID.primaryButton.rawValue)
            .padding(.horizontal, Theme.pagePadding)
            .padding(.bottom, 14)
        }
        .foregroundStyle(Theme.text)
    }
}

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
            StreakWindow(count: model.streak.count)
                .frame(width: 240, height: 240)
                .padding(.top, 30)
            Text("day streak")
                .font(Theme.display(28))
                .padding(.top, 20)
            WeekRow(days: model.streak.lastSeven)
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
            .buttonStyle(MainButtonStyle(kind: .eggshell))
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

/// A round window holding the streak number.
struct StreakWindow: View {
    let count: Int

    var body: some View {
        ZStack {
            Canvas { context, size in
                let scale = min(size.width, size.height) / 260
                context.scaleBy(x: scale, y: scale)
                func circle(_ radius: CGFloat) -> Path {
                    return Path(ellipseIn: CGRect(x: 130 - radius, y: 130 - radius, width: radius * 2, height: radius * 2))
                }
                let ink = GraphicsContext.Shading.color(Theme.eggshell)
                context.stroke(circle(126), with: ink, lineWidth: 2.5)
                context.stroke(
                    circle(115), with: ink,
                    style: StrokeStyle(lineWidth: 6, lineCap: .round, dash: [0.1, 30.01])
                )
                let square = Path(CGRect(x: 56, y: 56, width: 148, height: 148))
                context.stroke(square, with: ink, lineWidth: 1.25)
                let turned = square.applying(
                    CGAffineTransform(translationX: 130, y: 130).rotated(by: .pi / 4).translatedBy(x: -130, y: -130)
                )
                context.stroke(turned, with: ink, lineWidth: 1.25)
                context.fill(circle(74), with: .color(Theme.green))
                context.stroke(circle(74), with: ink, lineWidth: 2)
            }
            Text("\(count)")
                .font(Theme.display(88))
                .minimumScaleFactor(0.5)
                .lineLimit(1)
                .frame(maxWidth: 120)
        }
        .accessibilityElement()
        .accessibilityLabel("\(count) day streak")
    }
}

/// Seven diamonds for the last week, ending with today.
struct WeekRow: View {
    let days: [DayStatus]

    var body: some View {
        HStack(spacing: 14) {
            ForEach(Array(days.enumerated()), id: \.offset) { index, status in
                let isToday = index == days.count - 1
                ZStack {
                    switch status {
                    case .done:
                        Diamond().fill(Theme.eggshell).frame(width: isToday ? 16 : 14, height: isToday ? 16 : 14)
                    case .frozen:
                        // A frozen day: an outline with a small solid centre.
                        Diamond().stroke(Theme.eggshell, lineWidth: 1.5).frame(width: 12, height: 12)
                        Diamond().fill(Theme.eggshell).frame(width: 5, height: 5)
                    case .missed, .pending:
                        Diamond().stroke(Theme.eggshell, lineWidth: 1.5).frame(width: 12, height: 12)
                    }
                    if isToday {
                        Diamond().stroke(Theme.eggshell, lineWidth: 1.5).frame(width: 24, height: 24)
                    }
                }
                .frame(width: isToday ? 26 : 14, height: 26)
            }
        }
        .accessibilityElement()
        .accessibilityLabel(label)
    }

    private var label: String {
        let done = days.filter { $0 == .done }.count
        let frozen = days.filter { $0 == .frozen }.count
        var text = "\(done) of the last 7 days read"
        if frozen > 0 {
            text += ", \(frozen) covered by a freeze"
        }
        return text
    }
}
