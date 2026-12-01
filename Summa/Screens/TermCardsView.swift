import SummaKit
import SwiftUI

/// The key term cards shown before reading. Next term by button or by swiping.
struct TermCardsView: View {
    @Environment(AppModel.self) private var model
    let articleID: String
    let index: Int
    @Environment(\.dynamicTypeSize) private var typeSize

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
                cardArea(term)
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

    /// At accessibility sizes the card can be taller than the space, so it scrolls.
    @ViewBuilder
    private func cardArea(_ term: Term) -> some View {
        if typeSize.isAccessibilitySize {
            ScrollView {
                TermCard(term: term, quote: quote(for: term))
                    .padding(.bottom, 14)
            }
        } else {
            TermCard(term: term, quote: quote(for: term))
        }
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

/// One term card, drawn as the top of a small stack.
struct TermCard: View {
    let term: Term
    /// A line from the Summa that uses the term.
    let quote: AttributedString?
    var quoteSource = "From today's article"

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(term.latin ?? "")
                    .font(Theme.serif(16))
                    .italic()
                    .foregroundStyle(Theme.quiet)
                Spacer()
                ZStack {
                    Diamond().stroke(Theme.green, lineWidth: 1.5).frame(width: 20, height: 20)
                    Diamond().fill(Theme.green).frame(width: 10, height: 10)
                }
                .accessibilityHidden(true)
            }
            Text(term.english.prefix(1).uppercased() + term.english.dropFirst())
                .font(Theme.display(40))
                .minimumScaleFactor(0.7)
                .lineLimit(2)
                .padding(.top, 10)
                .accessibilityAddTraits(.isHeader)
            Text(term.definition)
                .font(Theme.serif(20))
                .lineSpacing(5)
                .padding(.top, 18)
            if let example = term.example {
                Text(example)
                    .font(Theme.serif(17))
                    .lineSpacing(4)
                    .padding(.top, 12)
            }
            if let quote {
                Spacer(minLength: 20)
                PullQuoteView(text: quote, source: quoteSource, size: 17)
            } else {
                Spacer(minLength: 0)
            }
        }
        .padding(EdgeInsets(top: 28, leading: 24, bottom: 24, trailing: 24))
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Theme.lightEggshell)
        .overlay(Rectangle().strokeBorder(Theme.green, lineWidth: 1.5))
        .background {
            // Two more cards peeking out below and to the right.
            ZStack {
                Rectangle().fill(Theme.eggshell)
                    .overlay(Rectangle().strokeBorder(Theme.green, lineWidth: 1.5))
                    .offset(x: 12, y: 12)
                Rectangle().fill(Theme.eggshell)
                    .overlay(Rectangle().strokeBorder(Theme.green, lineWidth: 1.5))
                    .offset(x: 6, y: 6)
            }
        }
        .foregroundStyle(Theme.text)
    }
}
