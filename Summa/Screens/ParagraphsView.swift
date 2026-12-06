import SummaKit
import SwiftUI

/// The paragraphs of one passage, with its key terms marked.
struct ParagraphsView: View {
    let passage: Passage
    let leadIn: String?
    var raisedInitial = false
    let occurrences: [String: [TermOccurrence]]
    /// Reading text size in points.
    let size: CGFloat

    var body: some View {
        let items = LessonText.paragraphs(
            of: passage, leadIn: leadIn, occurrences: occurrences[passage.id] ?? [],
            raisedInitial: raisedInitial, size: size
        )
        ForEach(0..<items.count, id: \.self) { index in
            let paragraph = items[index]
            Text(paragraph)
                .font(Theme.serif(size))
                .lineSpacing(size * 0.28)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
