import SummaKit
import SwiftUI

/// The key term cards shown before reading. Next term by button or by swiping.
struct TermCardsView: View {
    @Environment(AppModel.self) private var model
    let articleID: String
    let index: Int

    var body: some View {
        let terms = model.content.keyTerms(forArticle: articleID)
        let article = model.content.article(articleID)
        VStack(spacing: 0) {
            LessonHeaderView(minutesLeft: model.engine.minutesLeft, onClose: model.closeSession) {
                StepDiamondsView(count: terms.count, current: index, label: "Term \(index + 1) of \(terms.count)")
            }
            VStack(alignment: .leading, spacing: 0) {
                if let article {
                    LocationLineView(parts: model.location(of: article))
                }
                SectionLabelView(title: "Key terms", trailing: "\(index + 1) of \(terms.count)")
                    .padding(.top, 18)
            }
            .padding(.horizontal, Theme.pagePadding)
            .padding(.top, 8)

            if terms.indices.contains(index) {
                let term = terms[index]
                TermCardAreaView(term: term, quote: quote(for: term))
                    .padding(.leading, Theme.pagePadding)
                    .padding(.trailing, Theme.pagePadding + 6)
                    .padding(.top, 24)
                    .padding(.bottom, 30)
                    .id(term.id)
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .move(edge: .leading).combined(with: .opacity)
                    ))
                    .gesture(
                        DragGesture(minimumDistance: 24).onEnded { value in
                            if value.translation.width < -50 {
                                next()
                            }
                        }
                    )
            }
            Spacer(minLength: 0)
            PinnedBottomView(
                progress: Double(index + 1) / Double(max(1, terms.count)),
                progressLabel: "Terms seen"
            ) {
                Button(action: next) {
                    ArrowLabelView(title: index + 1 < terms.count ? "Next term" : "Start reading")
                }
                .buttonStyle(MainButtonStyle())
                .accessibilityIdentifier(AccessibilityID.primaryButton.rawValue)
                .padding(.top, 18)
            }
        }
        .foregroundStyle(Theme.text)
    }

    private func next() {
        withAnimation(.easeInOut(duration: 0.22)) {
            model.advance()
        }
    }

    private func quote(for term: Term) -> AttributedString? {
        guard let pointer = term.sourceQuote, let text = model.quoteText(at: pointer) else {
            return nil
        }
        return LessonText.quote("\u{201C}\(text)\u{201D}")
    }
}
