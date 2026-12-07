import SwiftUI

/// The key term cards shown before reading. Next term by button.
struct TermCardsView: View {
    @Environment(AppModel.self) private var model
    let articleID: String
    let index: Int

    var body: some View {
        let terms = model.content.keyTerms(forArticle: articleID)
        let article = model.content.article(articleID)
        VStack(spacing: 0) {
            LessonHeaderView(
                onClose: model.closeSession, stepCount: terms.count, currentStep: index,
                stepLabel: "Term \(index + 1) of \(terms.count)"
            )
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
            }
            Spacer(minLength: 0)
            VStack(spacing: 0) {
                ProgressLineView(
                    value: Double(index + 1) / Double(max(1, terms.count)),
                    label: "Terms seen"
                )
                Button(action: next) {
                    ArrowLabelView(title: index + 1 < terms.count ? "Next term" : "Start reading")
                }
                .buttonStyle(.glassProminent)
                .buttonSizing(.flexible)
                .controlSize(.large)
                .font(Theme.display(22))
                .tint(Theme.green)
                .foregroundStyle(Theme.eggshell)
                .accessibilityIdentifier(AccessibilityID.primaryButton.rawValue)
                .padding(.top, 18)
                .padding(.horizontal, Theme.pagePadding)
                .padding(.bottom, 14)
            }
            .background(Theme.eggshell)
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
