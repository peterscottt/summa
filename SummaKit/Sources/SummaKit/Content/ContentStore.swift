import Foundation

public enum ContentError: Error, Equatable, Sendable {
    case unsupportedFormat(Int)
    case duplicateID(String)
    case missingReference(String)
    case badPointer(String)
    case badQuiz(String)
}

/// Validated, indexed view of a `ContentBundle`. Creating one fails loudly on any
/// broken reference or pointer, so bad content can never reach a reader.
public struct ContentStore: Sendable {
    public static let supportedFormatVersion = 1

    public let bundle: ContentBundle
    private let articlesByID: [String: Article]
    private let passagesByID: [String: Passage]
    private let passagesByArticle: [String: [Passage]]
    private let termsByID: [String: Term]
    private let keyTermIDsByArticle: [String: [String]]
    private let quizByArticle: [String: [QuizQuestion]]

    public init(bundle: ContentBundle) throws {
        guard bundle.formatVersion == Self.supportedFormatVersion else {
            throw ContentError.unsupportedFormat(bundle.formatVersion)
        }

        let parts = try Self.index(bundle.parts, kind: "part") { $0.id }
        let treatises = try Self.index(bundle.treatises, kind: "treatise") { $0.id }
        let questions = try Self.index(bundle.questions, kind: "question") { $0.id }
        let articles = try Self.index(bundle.articles, kind: "article") { $0.id }
        let passages = try Self.index(bundle.passages, kind: "passage") { $0.id }
        let terms = try Self.index(bundle.terms, kind: "term") { $0.id }
        let keyTerms = try Self.index(bundle.articleKeyTerms, kind: "key terms for article") { $0.articleID }
        _ = try Self.index(bundle.quizQuestions, kind: "quiz question") { $0.id }

        for treatise in bundle.treatises {
            try Self.require(parts[treatise.partID], "part \(treatise.partID)")
        }
        for question in bundle.questions {
            try Self.require(parts[question.partID], "part \(question.partID)")
            try Self.require(treatises[question.treatiseID], "treatise \(question.treatiseID)")
        }
        for article in bundle.articles {
            try Self.require(questions[article.questionID], "question \(article.questionID)")
        }
        for passage in bundle.passages {
            try Self.require(articles[passage.articleID], "article \(passage.articleID)")
        }
        for term in bundle.terms {
            if let quote = term.sourceQuote {
                _ = try Self.resolve(quote, in: passages)
            }
        }
        for occurrence in bundle.termOccurrences {
            try Self.require(terms[occurrence.termID], "term \(occurrence.termID)")
            _ = try Self.resolve(occurrence.pointer, in: passages)
        }
        for entry in bundle.articleKeyTerms {
            try Self.require(articles[entry.articleID], "article \(entry.articleID)")
            for termID in entry.termIDs {
                try Self.require(terms[termID], "term \(termID)")
            }
        }

        var liveQuiz: [String: [QuizQuestion]] = [:]
        for question in bundle.quizQuestions {
            try Self.require(articles[question.articleID], "article \(question.articleID)")
            guard question.options.count == 3 else {
                throw ContentError.badQuiz("\(question.id): needs exactly 3 options")
            }
            guard question.options.indices.contains(question.correctIndex) else {
                throw ContentError.badQuiz("\(question.id): correctIndex out of range")
            }
            _ = try Self.resolve(question.evidence, in: passages)
            if question.status != .retired {
                liveQuiz[question.articleID, default: []].append(question)
            }
        }
        for article in bundle.articles where article.hasLesson {
            let live = liveQuiz[article.id] ?? []
            guard live.count == QuizType.allCases.count,
                  Set(live.map(\.type)) == Set(QuizType.allCases)
            else {
                throw ContentError.badQuiz("\(article.id): needs one live question of each type")
            }
            liveQuiz[article.id] = live.sorted { $0.type.sortIndex < $1.type.sortIndex }
        }

        for entry in bundle.readingOrder {
            guard let article = articles[entry.articleID], article.hasLesson else {
                throw ContentError.missingReference("lesson for article \(entry.articleID)")
            }
        }

        self.bundle = bundle
        self.articlesByID = articles
        self.passagesByID = passages
        self.passagesByArticle = Dictionary(grouping: bundle.passages, by: { $0.articleID })
            .mapValues { $0.sorted { $0.order < $1.order } }
        self.termsByID = terms
        self.keyTermIDsByArticle = keyTerms.mapValues { $0.termIDs }
        self.quizByArticle = liveQuiz
    }

    // MARK: Loading

    public static func load(data: Data) throws -> ContentStore {
        try ContentStore(bundle: JSONDecoder().decode(ContentBundle.self, from: data))
    }

    public static func load(url: URL) throws -> ContentStore {
        try load(data: Data(contentsOf: url))
    }

    // MARK: Lookups

    public func article(_ id: String) -> Article? {
        articlesByID[id]
    }

    public func question(_ id: String) -> Question? {
        bundle.questions.first { $0.id == id }
    }

    /// Questions of a part in order.
    public func questions(inPart partID: String) -> [Question] {
        bundle.questions.filter { $0.partID == partID }.sorted { $0.number < $1.number }
    }

    /// Articles of a question in order.
    public func articles(inQuestion questionID: String) -> [Article] {
        bundle.articles.filter { $0.questionID == questionID }.sorted { $0.number < $1.number }
    }

    /// Passages of an article in reading order.
    public func passages(forArticle id: String) -> [Passage] {
        passagesByArticle[id] ?? []
    }

    /// The term cards shown before reading, in order.
    public func keyTerms(forArticle id: String) -> [Term] {
        (keyTermIDsByArticle[id] ?? []).compactMap { termsByID[$0] }
    }

    /// The article's live questions, ordered says, means, argues.
    public func quiz(forArticle id: String) -> [QuizQuestion] {
        quizByArticle[id] ?? []
    }

    /// A live quiz question by id. Retired questions are not returned.
    public func quizQuestion(_ id: String) -> QuizQuestion? {
        bundle.quizQuestions.first { $0.id == id && $0.status != .retired }
    }

    /// The real text a pointer refers to.
    public func text(at pointer: TextPointer) throws -> String {
        try Self.resolve(pointer, in: passagesByID)
    }

    /// Lesson articles of a section in the order they are served.
    public func lessonArticles(section: String) -> [Article] {
        bundle.readingOrder
            .filter { $0.section == section }
            .sorted { $0.order < $1.order }
            .compactMap { articlesByID[$0.articleID] }
    }

    /// The first lesson article of a section that is not in `finished`.
    public func nextArticle(section: String, finished: Set<String>) -> Article? {
        lessonArticles(section: section).first { !finished.contains($0.id) }
    }

    // MARK: Helpers

    private static func index<T>(_ items: [T], kind: String, id: (T) -> String) throws -> [String: T] {
        var result: [String: T] = [:]
        for item in items {
            let key = id(item)
            guard result[key] == nil else {
                throw ContentError.duplicateID("\(kind) \(key)")
            }
            result[key] = item
        }
        return result
    }

    private static func require<T>(_ value: T?, _ what: String) throws {
        if value == nil {
            throw ContentError.missingReference(what)
        }
    }

    private static func resolve(_ pointer: TextPointer, in passages: [String: Passage]) throws -> String {
        guard let passage = passages[pointer.passageID] else {
            throw ContentError.missingReference("passage \(pointer.passageID)")
        }
        let scalars = Array(passage.text.unicodeScalars)
        guard pointer.start >= 0, pointer.start < pointer.end, pointer.end <= scalars.count else {
            throw ContentError.badPointer("\(pointer.passageID) [\(pointer.start), \(pointer.end))")
        }
        var view = String.UnicodeScalarView()
        view.append(contentsOf: scalars[pointer.start..<pointer.end])
        return String(view)
    }
}
