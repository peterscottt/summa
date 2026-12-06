import SummaKit
import SwiftUI

/// The text of one part of an article, set the same way in lessons and in the Book.
struct ArticleTextView: View {
    enum Part: Int, CaseIterable {
        case objections, answer, replies

        var title: String {
            switch self {
            case .objections: return "Objections"
            case .answer: return "Answer"
            case .replies: return "Replies"
            }
        }
    }

    @Environment(AppModel.self) private var model
    let articleID: String
    let part: Part
    /// Reading text size in points.
    var size: CGFloat = 18

    var body: some View {
        let occurrences = Dictionary(
            grouping: model.content.bundle.termOccurrences.filter { $0.pointer.passageID.hasPrefix(articleID + ".") },
            by: { $0.pointer.passageID }
        )
        VStack(alignment: .leading, spacing: 14) {
            switch part {
            case .objections:
                ForEach(passages.filter { $0.kind == .objection }) { passage in
                    ParagraphsView(passage: passage, leadIn: "Objection \(passage.number ?? 0).", occurrences: occurrences, size: size)
                }
            case .answer:
                ForEach(passages.filter { $0.kind == .onTheContrary }) { passage in
                    PullQuoteView(
                        label: "On the contrary",
                        text: joined(LessonText.paragraphs(
                            of: passage, occurrences: occurrences[passage.id] ?? [], size: size + 2
                        )),
                        size: size + 2
                    )
                    .padding(.bottom, 4)
                }
                HStack(spacing: 12) {
                    Text("I answer that").summaLabel(tracking: 1.7)
                    Rectangle().fill(Theme.green).frame(height: 1)
                }
                ForEach(passages.filter { $0.kind == .answer }) { passage in
                    ParagraphsView(passage: passage, leadIn: nil, raisedInitial: true, occurrences: occurrences, size: size)
                }
            case .replies:
                ForEach(passages.filter { $0.kind == .reply }) { passage in
                    ParagraphsView(passage: passage, leadIn: "Reply to Objection \(passage.number ?? 0).", occurrences: occurrences, size: size)
                }
            }
        }
    }

    private var passages: [Passage] {
        return model.content.passages(forArticle: articleID)
    }

    private func joined(_ items: [AttributedString]) -> AttributedString {
        var result = AttributedString()
        for index in 0..<items.count {
            let item = items[index]
            if index > 0 { result.append(AttributedString("\n")) }
            result.append(item)
        }
        return result
    }
}

extension View {
    /// Opens a term card when a tappable key term in the text is tapped.
    func opensTermCards(model: AppModel) -> some View {
        return environment(\.openURL, OpenURLAction { url in
            guard url.scheme == LessonText.termScheme, let id = url.host() else {
                return .systemAction
            }
            guard let term = model.content.bundle.terms.first(where: { $0.id == id }) else {
                print("😡 ERROR: A key-term link names a missing term: \(id).")
                model.openTerm = nil
                return .handled
            }
            model.openTerm = term
            return .handled
        })
    }
}
