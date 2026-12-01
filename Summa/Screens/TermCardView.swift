import SummaKit
import SwiftUI

/// One term card, drawn as the top of a small stack.
struct TermCardView: View {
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
