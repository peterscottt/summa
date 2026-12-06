import SummaKit
import SwiftUI

/// At accessibility sizes the card can be taller than the space, so it scrolls.
struct TermCardAreaView: View {
    let term: Term
    let quote: AttributedString?
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if typeSize.isAccessibilitySize {
            ScrollView {
                TermCardView(term: term, quote: quote)
                    .padding(.bottom, 14)
            }
        } else {
            TermCardView(term: term, quote: quote)
        }
    }
}
