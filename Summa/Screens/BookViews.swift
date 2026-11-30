import SummaKit
import SwiftUI

enum BookRoute: Hashable {
    case question(String)
    case article(String)
}

/// The Book tab: the text as a plain book. Reading here does not count toward
/// the streak, the map, mastery or the app unlock.
struct BookTab: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        NavigationStack(path: $model.bookPath) {
            BookContentsView()
                .toolbar(.hidden, for: .navigationBar)
                .navigationDestination(for: BookRoute.self) { route in
                    Group {
                        switch route {
                        case let .question(id): BookQuestionView(questionID: id)
                        case let .article(id): BookArticleView(articleID: id)
                        }
                    }
                    .toolbar(.hidden, for: .navigationBar)
                }
        }
        .tint(Theme.text)
    }
}

// MARK: Contents

struct BookContentsView: View {
    @Environment(AppModel.self) private var model
    @State private var query = ""
    @State private var openParts: Set<String> = []
    @FocusState private var searching: Bool

    private var results: [BookSearchResult] {
        return BookSearch.search(query, in: model.content)
    }
    private var isSearching: Bool {
        return query.trimmingCharacters(in: .whitespaces).count >= 2
    }

    var body: some View {
        VStack(spacing: 0) {
            TilePattern(color: Theme.green, tile: 22).frame(height: 22).clipped()
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text("Summa Theologiae")
                        .font(Theme.display(34))
                        .frame(maxWidth: .infinity)
                        .padding(.top, 16)
                        .accessibilityAddTraits(.isHeader)
                    searchField.padding(.top, 14)
                    if isSearching {
                        searchResults
                    } else {
                        bookmarks
                        parts
                    }
                }
                .padding(.horizontal, Theme.pagePadding)
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.immediately)
            SummaTabBar()
        }
        .foregroundStyle(Theme.text)
        .background(Theme.eggshell.ignoresSafeArea())
        .onAppear {
            if openParts.isEmpty, let first = model.content.bundle.parts.sorted(by: { $0.order < $1.order }).first {
                openParts = [first.id]
            }
        }
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            SearchGlass().stroke(Theme.green, lineWidth: 1.8).frame(width: 17, height: 17)
            TextField(
                "", text: $query,
                prompt: Text("Search a word or a citation").foregroundStyle(Theme.quiet)
            )
            .font(Theme.serif(17))
            .focused($searching)
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)
            .submitLabel(.search)
            .accessibilityIdentifier("bookSearch")
            .accessibilityLabel("Search the Summa")
            if !query.isEmpty {
                Button {
                    query = ""
                } label: {
                    CrossShape().stroke(Theme.quiet, lineWidth: 1.6).frame(width: 11, height: 11)
                        .frame(width: 32, height: 44)
                }
                .accessibilityLabel("Clear search")
            }
        }
        .padding(.leading, 14)
        .padding(.trailing, 4)
        .frame(height: 48)
        .background(Theme.lightEggshell)
        .overlay(Rectangle().strokeBorder(Theme.green, lineWidth: 1.5))
    }

    @ViewBuilder
    private var searchResults: some View {
        let found = results
        Text(found.isEmpty ? "Nothing found" : (found.count == 1 ? "1 result" : "\(found.count) results"))
            .font(Theme.serif(13))
            .foregroundStyle(Theme.quiet)
            .padding(.top, 14)
            .accessibilityIdentifier("searchCount")
        ForEach(found) { result in
            if let article = model.content.article(result.articleID) {
                NavigationLink(value: BookRoute.article(article.id)) {
                    VStack(alignment: .leading, spacing: 4) {
                        LocationLine(parts: model.location(of: article))
                        Text(article.title).font(Theme.serif(17, weight: .semibold))
                        if !result.snippet.isEmpty {
                            Text(result.snippet)
                                .font(Theme.serif(15))
                                .foregroundStyle(Theme.quiet)
                                .lineLimit(3)
                        }
                    }
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 12)
                    .overlay(alignment: .bottom) { Theme.hairline.frame(height: 1) }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
    }

    @ViewBuilder
    private var bookmarks: some View {
        let ids = model.bookmarks
        if !ids.isEmpty {
            SectionLabel(title: "Bookmarks").padding(.top, 22)
            ForEach(ids, id: \.self) { id in
                if let article = model.content.article(id) {
                    NavigationLink(value: BookRoute.article(id)) {
                        bookmarkRow(model.location(of: article).joined(separator: " · "), article.title)
                    }
                    .buttonStyle(.plain)
                } else if let question = model.content.question(id) {
                    NavigationLink(value: BookRoute.question(id)) {
                        bookmarkRow("Part \(question.partID) · Question \(question.number)", question.title)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func bookmarkRow(_ place: String, _ title: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(place).font(Theme.serif(13)).foregroundStyle(Theme.quiet)
            Text(title).font(Theme.serif(17)).multilineTextAlignment(.leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 10)
        .overlay(alignment: .bottom) { Theme.hairline.frame(height: 1) }
        .contentShape(Rectangle())
    }

    private var parts: some View {
        VStack(spacing: 0) {
            ForEach(model.content.bundle.parts.sorted { $0.order < $1.order }) { part in
                let questions = model.content.questions(inPart: part.id)
                let isOpen = openParts.contains(part.id)
                Button {
                    if isOpen { openParts.remove(part.id) } else { openParts.insert(part.id) }
                } label: {
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Text("Part \(part.id)").font(Theme.display(24))
                        Text(questions.count == 1 ? "1 question" : "\(questions.count) questions")
                            .font(Theme.serif(13))
                            .foregroundStyle(Theme.quiet)
                        Spacer()
                        ChevronVertical(pointsUp: isOpen)
                            .stroke(Theme.green, lineWidth: 1.8)
                            .frame(width: 12, height: 7)
                    }
                    .frame(height: 54)
                    .overlay(alignment: .bottom) { Theme.green.frame(height: 1.5) }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityValue(isOpen ? "Open" : "Closed")
                if isOpen {
                    ForEach(questions) { question in
                        NavigationLink(value: BookRoute.question(question.id)) {
                            questionRow(question)
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("question-\(question.id)")
                    }
                }
            }
        }
        .padding(.top, 10)
    }

    private func questionRow(_ question: Question) -> some View {
        let read = model.finishedNumbers(in: question).count
        let status = model.status(of: question)
        return HStack(spacing: 12) {
            Text("\(question.number)")
                .font(Theme.display(20))
                .foregroundStyle(Theme.green)
                .frame(width: 26, alignment: .leading)
            Text(question.title)
                .font(Theme.serif(17, weight: status == .inProgress ? .semibold : .regular))
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(read > 0 ? "\(read) of \(question.articleCount)" : "\(question.articleCount) articles")
                .font(Theme.serif(13))
                .foregroundStyle(Theme.quiet)
            StatusDiamond(status: status)
        }
        .padding(.vertical, 8)
        .frame(minHeight: 50)
        .overlay(alignment: .bottom) { Theme.hairline.frame(height: 1) }
        .contentShape(Rectangle())
    }
}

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
                BackLink(title: "Contents") { model.bookPath.removeAll() }
                Spacer()
                BookmarkButton(isOn: model.bookmarks.contains(questionID), label: "Bookmark this question") {
                    model.toggleBookmark(questionID)
                }
            }
            .padding(.horizontal, 12)
            .padding(.top, 6)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let question {
                        LocationLine(parts: ["Part \(question.partID)", "Question \(question.number)"])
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
                    SectionLabel(title: "Articles").padding(.top, 22)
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
            SummaTabBar()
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
            StatusDiamond(status: isRead ? .read : (isToday ? .inProgress : .notRead))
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
                BackLink(title: backTitle(article)) {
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
                BookmarkButton(isOn: model.bookmarks.contains(articleID), label: "Bookmark this article") {
                    model.toggleBookmark(articleID)
                }
            }
            .padding(.horizontal, 12)
            .padding(.top, 6)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let article {
                        LocationLine(parts: model.location(of: article))
                        Text(article.title)
                            .font(Theme.display(32))
                            .padding(.top, 6)
                            .accessibilityAddTraits(.isHeader)
                    }
                    ForEach(ArticleText.Part.allCases, id: \.self) { part in
                        if part != .replies || hasReplies {
                            SectionLabel(title: part.title).padding(.top, part == .objections ? 18 : 26)
                            ArticleText(articleID: articleID, part: part, size: model.readingSize)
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
            TermCard(term: term, quote: nil)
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

// MARK: Small shapes

private struct SearchGlass: Shape {
    func path(in rect: CGRect) -> Path {
        let scale = min(rect.width, rect.height) / 18
        var path = Path()
        path.addEllipse(in: CGRect(x: 2, y: 2, width: 11, height: 11))
        path.move(to: CGPoint(x: 11.8, y: 11.8))
        path.addLine(to: CGPoint(x: 16.5, y: 16.5))
        return path.applying(CGAffineTransform(scaleX: scale, y: scale))
    }
}

struct ChevronVertical: Shape {
    var pointsUp = false

    func path(in rect: CGRect) -> Path {
        var path = Path()
        if pointsUp {
            path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.midX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        } else {
            path.move(to: CGPoint(x: rect.minX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        }
        return path
    }
}
