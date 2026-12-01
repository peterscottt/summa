import SummaKit
import SwiftUI

/// The reading page for one step of an article: objections, answer, or replies.
/// The next-step button stays locked until the reader has scrolled to the end.
struct ReadingView: View {
    typealias Part = ArticleText.Part

    @Environment(AppModel.self) private var model
    let articleID: String
    let part: Part

    @State private var position = ScrollPosition(edge: .top)
    @State private var metrics = ScrollMetrics()
    @State private var reachedEnd = false

    var body: some View {
        let article = model.content.article(articleID)
        let stepCount = hasReplies ? 3 : 2
        VStack(spacing: 0) {
            LessonHeaderView(minutesLeft: model.engine.minutesLeft, onClose: model.closeSession) {
                StepDiamondsView(
                    count: stepCount, current: part.rawValue, connected: true,
                    label: "Step \(part.rawValue + 1) of \(stepCount): \(part.title)"
                )
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let article {
                        LocationLineView(parts: model.location(of: article))
                        Text(article.title)
                            .font(Theme.display(32))
                            .padding(.top, 6)
                            .accessibilityAddTraits(.isHeader)
                    }
                    SectionLabelView(title: part.title).padding(.top, 18)
                    ArticleText(articleID: articleID, part: part, size: model.readingSize)
                        .padding(.top, 14)
                }
                .padding(.horizontal, Theme.pagePadding)
                .padding(.top, 8)
                .padding(.bottom, 28)
            }
            .scrollPosition($position)
            .onScrollGeometryChange(for: ScrollMetrics.self) { geometry in
                ScrollMetrics(
                    offset: geometry.contentOffset.y + geometry.contentInsets.top,
                    viewport: geometry.containerSize.height - geometry.contentInsets.top - geometry.contentInsets.bottom,
                    content: geometry.contentSize.height
                )
            } action: { _, new in
                metrics = new
                if new.progress >= 0.985 {
                    reachedEnd = true
                }
            }
            PinnedBottomView(progress: reachedEnd ? 1 : metrics.progress, progressLabel: "\(part.title) read") {
                VStack(spacing: 2) {
                    if reachedEnd {
                        Button {
                            model.advance()
                        } label: {
                            ArrowLabelView(title: nextTitle)
                        }
                        .buttonStyle(MainButtonStyle())
                        .accessibilityIdentifier(AccessibilityID.primaryButton.rawValue)
                    } else {
                        // Reserves the button's space so the text does not jump.
                        Button {} label: {
                            ArrowLabelView(title: nextTitle)
                        }
                        .buttonStyle(MainButtonStyle())
                        .hidden()
                    }
                }
                .padding(.top, 4)
            }
        }
        .foregroundStyle(Theme.text)
        .animation(.easeOut(duration: 0.2), value: reachedEnd)
    }

    private var hasReplies: Bool {
        return model.content.passages(forArticle: articleID).contains { $0.kind == .reply }
    }

    private var nextTitle: String {
        switch part {
        case .objections: return "Answer"
        case .answer: return hasReplies ? "Replies" : "Quiz"
        case .replies: return "Quiz"
        }
    }
}

/// How far a scroll view has been scrolled.
struct ScrollMetrics: Equatable {
    var offset: CGFloat = 0
    var viewport: CGFloat = 0
    var content: CGFloat = 0

    /// 0 to 1. Content that fits without scrolling counts as fully read.
    var progress: Double {
        guard content > 0, viewport > 0 else { return 0 }
        if content <= viewport + 1 { return 1 }
        return Double(min(1, max(0, (offset + viewport) / content)))
    }
}
