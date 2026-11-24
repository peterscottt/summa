import SummaKit
import SwiftUI

/// The reading page for one step of an article: objections, answer, or replies.
/// The next-step button stays locked until the reader has scrolled to the end.
struct ReadingView: View {
    enum Part: Int {
        case objections, answer, replies

        var title: String {
            switch self {
            case .objections: "Objections"
            case .answer: "Answer"
            case .replies: "Replies"
            }
        }
    }

    @Environment(AppModel.self) private var model
    let articleID: String
    let part: Part

    @State private var position = ScrollPosition(edge: .top)
    @State private var metrics = ScrollMetrics()
    @State private var reachedEnd = false

    private var passages: [Passage] { model.content.passages(forArticle: articleID) }
    private var hasReplies: Bool { passages.contains { $0.kind == .reply } }
    private var occurrences: [String: [TermOccurrence]] {
        Dictionary(grouping: model.content.bundle.termOccurrences, by: { $0.pointer.passageID })
    }

    private var nextTitle: String {
        switch part {
        case .objections: "Answer"
        case .answer: hasReplies ? "Replies" : "Quiz"
        case .replies: "Quiz"
        }
    }

    var body: some View {
        let article = model.content.article(articleID)
        let stepCount = hasReplies ? 3 : 2
        VStack(spacing: 0) {
            LessonHeader(minutesLeft: model.engine.minutesLeft, onClose: model.closeSession) {
                StepDiamonds(
                    count: stepCount, current: part.rawValue, connected: true,
                    label: "Step \(part.rawValue + 1) of \(stepCount): \(part.title)"
                )
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let article {
                        LocationLine(parts: model.location(of: article))
                        Text(article.title)
                            .font(Theme.display(32))
                            .padding(.top, 6)
                            .accessibilityAddTraits(.isHeader)
                    }
                    SectionLabel(title: part.title).padding(.top, 18)
                    text.padding(.top, 14)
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
            PinnedBottom(progress: reachedEnd ? 1 : metrics.progress, progressLabel: "\(part.title) read") {
                VStack(spacing: 2) {
                    Button {
                        withAnimation(.easeInOut(duration: 0.35)) {
                            position.scrollTo(y: metrics.offset + metrics.viewport * 0.85)
                        }
                    } label: {
                        HStack(spacing: 8) {
                            ChevronDown().stroke(style: StrokeStyle(lineWidth: 1.8)).frame(width: 13, height: 7)
                            Text("Keep reading").font(Theme.serif(15, weight: .semibold))
                        }
                        .foregroundStyle(Theme.green)
                        .frame(minHeight: 44)
                        .padding(.horizontal, 16)
                        .contentShape(Rectangle())
                    }
                    .accessibilityIdentifier("keepReading")
                    .opacity(reachedEnd ? 0 : 1)
                    .disabled(reachedEnd)
                    .accessibilityHidden(reachedEnd)
                    Button {
                        model.advance()
                    } label: {
                        ArrowLabel(title: nextTitle)
                    }
                    .buttonStyle(MainButtonStyle())
                    .disabled(!reachedEnd)
                    .accessibilityIdentifier("primaryButton")
                    .accessibilityHint(reachedEnd ? "" : "Read to the end to unlock")
                }
                .padding(.top, 4)
            }
        }
        .foregroundStyle(Theme.text)
        .animation(.easeOut(duration: 0.2), value: reachedEnd)
    }

    @ViewBuilder
    private var text: some View {
        VStack(alignment: .leading, spacing: 14) {
            switch part {
            case .objections:
                ForEach(passages.filter { $0.kind == .objection }) { passage in
                    paragraphs(passage, leadIn: "Objection \(passage.number ?? 0).")
                }
            case .answer:
                ForEach(passages.filter { $0.kind == .onTheContrary }) { passage in
                    PullQuote(
                        label: "On the contrary",
                        text: joined(LessonText.paragraphs(
                            of: passage, occurrences: occurrences[passage.id] ?? [], font: Theme.serif(20)
                        )),
                        size: 20
                    )
                    .padding(.bottom, 4)
                }
                Text("I answer that").summaLabel(tracking: 1.7)
                ForEach(passages.filter { $0.kind == .answer }) { passage in
                    paragraphs(passage, leadIn: nil, raisedInitial: true)
                }
            case .replies:
                ForEach(passages.filter { $0.kind == .reply }) { passage in
                    paragraphs(passage, leadIn: "Reply to Objection \(passage.number ?? 0).")
                }
            }
        }
    }

    private func paragraphs(_ passage: Passage, leadIn: String?, raisedInitial: Bool = false) -> some View {
        let items = LessonText.paragraphs(
            of: passage, leadIn: leadIn, occurrences: occurrences[passage.id] ?? [], raisedInitial: raisedInitial
        )
        return ForEach(Array(items.enumerated()), id: \.offset) { _, paragraph in
            Text(paragraph)
                .font(Theme.readingFont)
                .lineSpacing(Theme.readingLineSpacing)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func joined(_ items: [AttributedString]) -> AttributedString {
        var result = AttributedString()
        for (index, item) in items.enumerated() {
            if index > 0 { result.append(AttributedString("\n")) }
            result.append(item)
        }
        return result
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

private struct ChevronDown: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        return path
    }
}
