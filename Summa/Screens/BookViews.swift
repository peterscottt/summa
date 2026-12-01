import SummaKit
import SwiftUI

// MARK: One question

struct BookQuestionView: View {
    @Environment(AppModel.self) private var model
    let questionID: String
    /// True while a sideways drag is in progress, so it does not also open the row under the finger.
    @State private var swiping = false

    var body: some View {
        let question = model.content.question(questionID)
        let articles = model.content.articles(inQuestion: questionID)
        VStack(spacing: 0) {
            HStack {
                BackLinkView(title: "Contents") { model.bookPath.removeAll() }
                Spacer()
                BookmarkButtonView(isOn: model.bookmarks.contains(questionID), label: "Bookmark this question") {
                    model.toggleBookmark(questionID)
                }
            }
            .padding(.horizontal, 12)
            .padding(.top, 6)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let question {
                        LocationLineView(parts: ["Part \(question.partID)", "Question \(question.number)"])
                        Text(question.title)
                            .font(Theme.display(38))
                            .padding(.top, 8)
                            .accessibilityAddTraits(.isHeader)
                        let read = model.finishedNumbers(in: question).count
                        Text("\(articles.count) articles · \(read) read")
                            .font(Theme.serif(14))
                            .foregroundStyle(Theme.quiet)
                            .padding(.top, 8)
                    }
                    SectionLabelView(title: "Articles").padding(.top, 22)
                    ForEach(articles) { article in
                        Button {
                            if !swiping { model.bookPath.append(.article(article.id)) }
                        } label: {
                            articleRow(article)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("article-\(article.id)")
                    }
                    neighbours(of: question)
                }
                .padding(.horizontal, Theme.pagePadding)
                .padding(.top, 12)
                .padding(.bottom, 12)
            }
            .sidewaysSwipe(
                left: { goToNeighbour(question, forward: true) },
                right: { goToNeighbour(question, forward: false) },
                isSwiping: $swiping
            )
            SummaTabBarView()
        }
        .foregroundStyle(Theme.text)
        .background(Theme.eggshell.ignoresSafeArea())
    }

    private func articleRow(_ article: Article) -> some View {
        let isRead = model.finished.contains(article.id)
        let isToday = !isRead && !model.isDoneToday && model.currentArticle?.id == article.id
        return HStack(spacing: 14) {
            Text("\(article.number)")
                .font(Theme.display(26))
                .foregroundStyle(Theme.green)
                .frame(width: 26, alignment: .leading)
            VStack(alignment: .leading, spacing: 3) {
                Text(article.title)
                    .font(Theme.serif(18, weight: isToday ? .semibold : .regular))
                    .multilineTextAlignment(.leading)
                if isRead {
                    Text("Read").font(Theme.serif(13)).foregroundStyle(Theme.quiet)
                } else if isToday {
                    Text("Today's lesson").font(Theme.serif(13, weight: .semibold)).foregroundStyle(Theme.green)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            StatusDiamondView(status: isRead ? .read : (isToday ? .inProgress : .notRead))
        }
        .padding(.vertical, 12)
        .frame(minHeight: 72)
        .overlay(alignment: .bottom) { Theme.hairline.frame(height: 1) }
        .contentShape(Rectangle())
    }

    private func neighbourQuestion(of question: Question?, forward: Bool) -> Question? {
        guard let question else { return nil }
        let all = model.content.questions(inPart: question.partID)
        return forward ? all.first { $0.number > question.number } : all.last { $0.number < question.number }
    }

    private func goToNeighbour(_ question: Question?, forward: Bool) {
        if let target = neighbourQuestion(of: question, forward: forward) {
            model.bookPath = [.question(target.id)]
        }
    }

    @ViewBuilder
    private func neighbours(of question: Question?) -> some View {
        if let question {
            let previous = neighbourQuestion(of: question, forward: false)
            let next = neighbourQuestion(of: question, forward: true)
            HStack {
                if let previous {
                    Button {
                        model.bookPath = [.question(previous.id)]
                    } label: {
                        HStack(spacing: 8) {
                            Chevron(pointsLeft: true).stroke(style: StrokeStyle(lineWidth: 1.8)).frame(width: 7, height: 12)
                            Text("Question \(previous.number)")
                        }
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .accessibilityIdentifier(AccessibilityID.bookPrevious.rawValue)
                }
                Spacer()
                if let next {
                    Button {
                        model.bookPath = [.question(next.id)]
                    } label: {
                        HStack(spacing: 8) {
                            Text("Question \(next.number)")
                            Chevron().stroke(style: StrokeStyle(lineWidth: 1.8)).frame(width: 7, height: 12)
                        }
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                    }
                    .accessibilityIdentifier(AccessibilityID.bookNext.rawValue)
                }
            }
            .buttonStyle(.plain)
            .font(Theme.serif(14, weight: .semibold))
            .foregroundStyle(Theme.green)
            .padding(.top, 14)
        }
    }
}

// MARK: One article

/// The whole article on one scrolling page. No steps, no quiz, no tab bar.
struct BookArticleView: View {
    @Environment(AppModel.self) private var model
    let articleID: String

    var body: some View {
        @Bindable var model = model
        let article = model.content.article(articleID)
        let hasReplies = model.content.passages(forArticle: articleID).contains { $0.kind == .reply }
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                BackLinkView(title: backTitle(article)) {
                    if !model.bookPath.isEmpty { model.bookPath.removeLast() }
                }
                Spacer()
                Button {
                    model.cycleTextSize()
                } label: {
                    Text("Aa")
                        .font(Theme.display(20))
                        .dynamicTypeSize(...DynamicTypeSize.large)
                        .foregroundStyle(Theme.green)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("textSize")
                .accessibilityLabel("Text size")
                .accessibilityValue("\(Int(model.readingSize)) points")
                BookmarkButtonView(isOn: model.bookmarks.contains(articleID), label: "Bookmark this article") {
                    model.toggleBookmark(articleID)
                }
            }
            .padding(.horizontal, 12)
            .padding(.top, 6)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let article {
                        LocationLineView(parts: model.location(of: article))
                        Text(article.title)
                            .font(Theme.display(32))
                            .padding(.top, 6)
                            .accessibilityAddTraits(.isHeader)
                    }
                    ForEach(ArticleTextView.Part.allCases, id: \.self) { part in
                        if part != .replies || hasReplies {
                            SectionLabelView(title: part.title).padding(.top, part == .objections ? 18 : 26)
                            ArticleTextView(articleID: articleID, part: part, size: model.readingSize)
                                .padding(.top, 14)
                        }
                    }
                    articleNeighbours(article)
                }
                .padding(.horizontal, Theme.pagePadding)
                .padding(.top, 8)
                .padding(.bottom, 40)
            }
            .id(articleID)
            .sidewaysSwipe(
                left: { go(to: neighbourRoute(of: article, forward: true)) },
                right: { go(to: neighbourRoute(of: article, forward: false)) }
            )
        }
        .foregroundStyle(Theme.text)
        .background(Theme.eggshell.ignoresSafeArea())
        .tint(Theme.text)
        .opensTermCards(model: model)
        .sheet(item: $model.openTerm) { term in
            TermCardView(term: term, quote: nil)
                .padding(Theme.pagePadding)
                .presentationDetents([.medium])
                .presentationBackground(Theme.eggshell)
        }
    }

    /// The article before or after this one in its question. After the last
    /// article, the next question's page; nothing before the first.
    private func neighbourRoute(of article: Article?, forward: Bool) -> (route: BookRoute, label: String)? {
        guard let article else { return nil }
        guard let question = model.question(of: article) else {
            print("😡 ERROR: Article \(article.id) has no question.")
            return nil
        }
        let siblings = model.content.articles(inQuestion: question.id)
        guard let index = siblings.firstIndex(where: { $0.id == article.id }) else {
            print("😡 ERROR: Article \(article.id) is not in its question's article list.")
            return nil
        }
        let target = forward ? index + 1 : index - 1
        if siblings.indices.contains(target) {
            let other = siblings[target]
            return (.article(other.id), "Article \(other.number)")
        }
        guard forward else { return nil }
        let all = model.content.questions(inPart: question.partID)
        guard let next = all.first(where: { $0.number > question.number }) else { return nil }
        return (.question(next.id), "Question \(next.number)")
    }

    private func go(to target: (route: BookRoute, label: String)?) {
        guard let target else { return }
        switch target.route {
        case let .question(id):
            model.bookPath = [.question(id)]
        case let .article(id):
            guard let article = model.content.article(id) else {
                print("😡 ERROR: No article with id \(id).")
                return
            }
            guard let question = model.question(of: article) else {
                print("😡 ERROR: Article \(article.id) has no question.")
                return
            }
            model.bookPath = [.question(question.id), .article(id)]
        }
    }

    @ViewBuilder
    private func articleNeighbours(_ article: Article?) -> some View {
        let previous = neighbourRoute(of: article, forward: false)
        let next = neighbourRoute(of: article, forward: true)
        HStack {
            if let previous {
                Button {
                    go(to: previous)
                } label: {
                    HStack(spacing: 8) {
                        Chevron(pointsLeft: true).stroke(style: StrokeStyle(lineWidth: 1.8)).frame(width: 7, height: 12)
                        Text(previous.label)
                    }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .accessibilityIdentifier(AccessibilityID.bookPrevious.rawValue)
            }
            Spacer()
            if let next {
                Button {
                    go(to: next)
                } label: {
                    HStack(spacing: 8) {
                        Text(next.label)
                        Chevron().stroke(style: StrokeStyle(lineWidth: 1.8)).frame(width: 7, height: 12)
                    }
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
                }
                .accessibilityIdentifier(AccessibilityID.bookNext.rawValue)
            }
        }
        .buttonStyle(.plain)
        .font(Theme.serif(14, weight: .semibold))
        .foregroundStyle(Theme.green)
        .padding(.top, 26)
    }

    private func backTitle(_ article: Article?) -> String {
        guard let article else { return "Back" }
        guard let question = model.question(of: article) else {
            print("😡 ERROR: Article \(article.id) has no question.")
            return "Back"
        }
        return "Question \(question.number)"
    }
}

// MARK: Sideways swipe

private extension View {
    /// A clear, mostly horizontal drag. Runs alongside scrolling and taps.
    func sidewaysSwipe(
        left: @escaping () -> Void, right: @escaping () -> Void, isSwiping: Binding<Bool>? = nil
    ) -> some View {
        return simultaneousGesture(
            DragGesture(minimumDistance: 30)
                .onChanged { drag in
                    guard let isSwiping else { return }
                    let sideways = abs(drag.translation.width) > 30
                        && abs(drag.translation.width) > 2 * abs(drag.translation.height)
                    if sideways != isSwiping.wrappedValue { isSwiping.wrappedValue = sideways }
                }
                .onEnded { drag in
                    let width = drag.translation.width
                    let height = drag.translation.height
                    if let isSwiping {
                        if abs(width) > 30, abs(width) > 2 * abs(height) { isSwiping.wrappedValue = true }
                        Task {
                            do {
                                try await Task.sleep(for: .seconds(0.3))
                            } catch {
                                print("😡 ERROR: The wait after a swipe was interrupted. \(error.localizedDescription)")
                            }
                            isSwiping.wrappedValue = false
                        }
                    }
                    guard abs(width) > 60, abs(width) > 2 * abs(height) else { return }
                    if width < 0 { left() } else { right() }
                }
        )
    }
}
