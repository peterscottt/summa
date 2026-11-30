import SummaKit
import SwiftUI

/// The first screen each day: the question, its rose window, and Begin.
struct TodayView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        // GeometryReader is needed here: the tile frame is fitted to the screen's size and safe areas, which only the proxy knows.
        GeometryReader { proxy in
            // The clearing is a whole number of tiles wide and tall, and its edges
            // run through tile centres, so the pattern meets it cleanly on every side.
            let tile: CGFloat = 44
            let full = CGSize(
                width: proxy.size.width,
                height: proxy.size.height + proxy.safeAreaInsets.top + proxy.safeAreaInsets.bottom
            )
            let frameWidth = ((full.width - 32) / tile).rounded(.down) * tile
            let left = (full.width - frameWidth) / 2
            let top = left
            let contentTop = max(46, proxy.safeAreaInsets.top - top + 34)
            let barHeight = 60 + proxy.safeAreaInsets.bottom
            let frameHeight = ((full.height - top - barHeight - 10) / tile).rounded(.down) * tile
            ZStack(alignment: .topLeading) {
                Theme.green
                TilePattern(tile: tile, phase: CGPoint(x: left - tile / 2, y: top - tile / 2))
                    .opacity(0.3)
                SteppedFrame()
                    .fill(Theme.green)
                    .frame(width: frameWidth, height: frameHeight)
                    .offset(x: left, y: top)
                content
                    .padding(.horizontal, 28)
                    .padding(.top, contentTop)
                    .padding(.bottom, 30)
                    .frame(width: frameWidth, height: frameHeight)
                    .offset(x: left, y: top)
                Button {
                    model.mapScreen = .treatise
                } label: {
                    HStack(spacing: 7) {
                        Chevron(pointsLeft: true).stroke(style: StrokeStyle(lineWidth: 1.8)).frame(width: 6, height: 11)
                        Text("Map").font(Theme.serif(14, weight: .semibold))
                    }
                    .frame(height: 36)
                    .padding(.horizontal, 6)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("todayBack")
                .accessibilityLabel("Back to the treatise")
                .offset(x: left + tile + 2, y: top + 1 + (contentTop - 46))
                SummaTabBar(dark: true)
                    .frame(width: full.width, height: 60)
                    .offset(y: full.height - barHeight)
            }
            .frame(width: full.width, height: full.height, alignment: .topLeading)
            .ignoresSafeArea()
        }
        .foregroundStyle(Theme.eggshell)
    }

    @ViewBuilder
    private var content: some View {
        if let article = model.currentArticle, let question = model.question(of: article) {
            VStack(spacing: 0) {
                Text("Summa · Part \(question.partID) · Question \(question.number)")
                    .summaLabel(color: Theme.eggshell)
                Text(question.title)
                    .font(Theme.display(56))
                    .lineSpacing(-6)
                    .minimumScaleFactor(0.6)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .multilineTextAlignment(.leading)
                    .padding(.top, 12)
                    .accessibilityAddTraits(.isHeader)
                if model.streak.count > 0 {
                    HStack(spacing: 10) {
                        Rectangle().frame(width: 22, height: 1)
                        Text("\(model.streak.count)-day streak")
                            .font(Theme.serif(14, weight: .semibold))
                        Rectangle().frame(width: 22, height: 1)
                    }
                    .padding(.top, 14)
                }
                RoseWindow(
                    count: question.articleCount,
                    read: model.finishedNumbers(in: question),
                    today: model.isDoneToday ? nil : article.number
                )
                .frame(maxWidth: 230)
                .padding(.top, 16)
                Spacer(minLength: 12)
                footer(article: article)
            }
        } else {
            sectionFinished
        }
    }

    @ViewBuilder
    private func footer(article: Article) -> some View {
        VStack(spacing: 4) {
            Text(model.isDoneToday ? "Done today · Next" : "Article \(article.number)")
                .summaLabel(color: Theme.eggshell)
                .accessibilityIdentifier("todayLabel")
            Text(article.title)
                .font(Theme.display(24))
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.7)
                .lineLimit(3)
            if model.isDoneToday {
                Text("Come back tomorrow.")
                    .font(Theme.serif(14))
                    .padding(.top, 8)
            } else {
                Button(model.isMidSession ? "Continue" : "Begin") {
                    model.showingSession = true
                }
                .buttonStyle(MainButtonStyle(kind: .eggshell))
                .accessibilityIdentifier("todayButton")
                .padding(.top, 10)
            }
        }
    }

    private var sectionFinished: some View {
        VStack(spacing: 12) {
            Spacer()
            Text("Treatise on Happiness")
                .summaLabel(color: Theme.eggshell)
            Text("Read")
                .font(Theme.display(56))
            Text("More is coming.")
                .font(Theme.serif(18))
            Spacer()
        }
    }
}

/// The clearing in the tile pattern: a rectangle with two steps cut from each corner.
struct SteppedFrame: Shape {
    var step: CGFloat = 22

    func path(in rect: CGRect) -> Path {
        let s = step
        let points: [CGPoint] = [
            CGPoint(x: 2 * s, y: 0), CGPoint(x: rect.width - 2 * s, y: 0),
            CGPoint(x: rect.width - 2 * s, y: s), CGPoint(x: rect.width - s, y: s),
            CGPoint(x: rect.width - s, y: 2 * s), CGPoint(x: rect.width, y: 2 * s),
            CGPoint(x: rect.width, y: rect.height - 2 * s), CGPoint(x: rect.width - s, y: rect.height - 2 * s),
            CGPoint(x: rect.width - s, y: rect.height - s), CGPoint(x: rect.width - 2 * s, y: rect.height - s),
            CGPoint(x: rect.width - 2 * s, y: rect.height), CGPoint(x: 2 * s, y: rect.height),
            CGPoint(x: 2 * s, y: rect.height - s), CGPoint(x: s, y: rect.height - s),
            CGPoint(x: s, y: rect.height - 2 * s), CGPoint(x: 0, y: rect.height - 2 * s),
            CGPoint(x: 0, y: 2 * s), CGPoint(x: s, y: 2 * s),
            CGPoint(x: s, y: s), CGPoint(x: 2 * s, y: s),
        ]
        var path = Path()
        path.addLines(points.map { CGPoint(x: rect.minX + $0.x, y: rect.minY + $0.y) })
        path.closeSubpath()
        return path
    }
}
