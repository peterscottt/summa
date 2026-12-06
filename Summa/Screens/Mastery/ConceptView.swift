import SummaKit
import SwiftUI

struct ConceptView: View {
    @Environment(AppModel.self) private var model
    let concept: Concept

    var body: some View {
        let term = model.content.term(concept.id)
        let uses = model.content.uses(ofConcept: concept.id)
        let read = uses.filter { model.finished.contains($0.id) }.count
        VStack(spacing: 0) {
            HStack {
                BackLinkView(title: "Mastery") { model.masteryConceptID = nil }
                Spacer()
                Text(concept.branch).summaLabel().padding(.trailing, 12)
            }
            .padding(.horizontal, 12)
            .padding(.top, 6)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let term {
                        (Text(term.english.capitalizedFirst).font(Theme.display(44))
                            + Text(term.latin.map { "  (\($0))" } ?? "")
                            .font(Theme.serif(20)).italic().foregroundStyle(Theme.quiet))
                            .padding(.top, 8)
                            .accessibilityAddTraits(.isHeader)
                        Text(model.masterySummary(of: concept.id))
                            .font(Theme.serif(14))
                            .foregroundStyle(Theme.quiet)
                            .padding(.top, 6)
                            .accessibilityIdentifier("conceptSummary")
                    }
                    ConceptLineageView(concept: concept).padding(.top, 22)
                    if let term {
                        Text(term.definition)
                            .font(Theme.serif(20))
                            .lineSpacing(5)
                            .padding(.top, 18)
                        if let pointer = term.sourceQuote, let quote = model.quoteText(at: pointer) {
                            PullQuoteView(
                                text: LessonText.quote("\u{201C}\(quote)\u{201D}"),
                                source: source(of: pointer),
                                size: 18
                            )
                            .padding(.top, 16)
                        }
                    }
                    SectionLabelView(title: "Uses", trailing: "\(read) of \(uses.count) read").padding(.top, 28)
                    ForEach(uses) { article in
                        Button {
                            // Uses open in the Book. Reading there does not count.
                            model.bookPath = [.question(article.questionID), .article(article.id)]
                            model.tab = .book
                        } label: {
                            HStack(spacing: 12) {
                                Text(article.title)
                                    .font(Theme.serif(17))
                                    .multilineTextAlignment(.leading)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                Text(citation(article)).font(Theme.serif(13)).foregroundStyle(Theme.quiet)
                                StatusDiamondView(status: model.finished.contains(article.id) ? .read : .notRead)
                            }
                            .padding(.vertical, 10)
                            .frame(minHeight: 58)
                            .overlay(alignment: .bottom) { Theme.hairline.frame(height: 1) }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("use-\(article.id)")
                    }
                }
                .padding(.horizontal, Theme.pagePadding)
                .padding(.bottom, 24)
            }
            SummaTabBarView()
        }
        .foregroundStyle(Theme.text)
        .background(Theme.eggshell.ignoresSafeArea())
    }

    private func source(of pointer: TextPointer) -> String? {
        guard let passage = model.content.bundle.passages.first(where: { $0.id == pointer.passageID }) else {
            print("😡 ERROR: No passage with id \(pointer.passageID).")
            return nil
        }
        guard let article = model.content.article(passage.articleID) else {
            print("😡 ERROR: Passage \(passage.id) points at missing article \(passage.articleID).")
            return nil
        }
        return "Summa \(citation(article)), \(passage.displayName)"
    }

    private func citation(_ article: Article) -> String {
        guard let question = model.question(of: article) else {
            print("😡 ERROR: Article \(article.id) has no question.")
            return ""
        }
        return "\(question.partID), \(question.number), \(article.number)"
    }
}
