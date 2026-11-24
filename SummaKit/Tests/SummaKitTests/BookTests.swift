import Foundation
import Testing
@testable import SummaKit

// Two questions with no lessons: I-II.1 (articles 1, 2) and I-II.2 (article 1).
private func makeBook() throws -> ContentStore {
    func article(_ question: Int, _ number: Int, _ title: String) -> Article {
        Article(id: "I-II.\(question).\(number)", questionID: "I-II.\(question)", number: number,
                title: title, wordCount: 10, hasLesson: false)
    }
    func passage(_ article: String, _ kind: PassageKind, _ order: Int, _ text: String) -> Passage {
        Passage(id: "\(article).\(kind.rawValue)", articleID: article, kind: kind, number: nil,
                order: order, paragraphs: [text])
    }
    let long = String(repeating: "word ", count: 20)
    let bundle = ContentBundle(
        formatVersion: 1,
        contentVersion: "test",
        parts: [Part(id: "I-II", title: "First Part of the Second Part", order: 2)],
        treatises: [Treatise(id: "happiness", partID: "I-II", title: "Treatise on Happiness",
                             firstQuestion: 1, lastQuestion: 5, hasLessons: true)],
        questions: [
            // Out of order on purpose.
            Question(id: "I-II.2", partID: "I-II", treatiseID: "happiness", number: 2, title: "Second", articleCount: 1),
            Question(id: "I-II.1", partID: "I-II", treatiseID: "happiness", number: 1, title: "First", articleCount: 2),
        ],
        articles: [
            article(1, 2, "Whether It Is Proper to the Rational Nature?"),
            article(1, 1, "Whether It Belongs to Man to Act for an End?"),
            article(2, 1, "Whether Happiness Consists in Wealth?"),
        ],
        passages: [
            passage("I-II.1.1", .objection, 1, "It would seem not."),
            passage("I-II.1.1", .answer, 2, long + "the _beatitude_ of man " + long),
            passage("I-II.1.2", .answer, 1, "Every agent acts for an end."),
            passage("I-II.2.1", .answer, 1, "Riches are sought for something else."),
        ],
        terms: [],
        termOccurrences: [],
        articleKeyTerms: [],
        quizQuestions: [],
        readingOrder: []
    )
    return try ContentStore(bundle: bundle)
}

@Test func lookupsComeBackInOrder() throws {
    let book = try makeBook()
    #expect(book.questions(inPart: "I-II").map(\.number) == [1, 2])
    #expect(book.articles(inQuestion: "I-II.1").map(\.number) == [1, 2])
    #expect(book.question("I-II.2")?.title == "Second")
    #expect(book.question("nope") == nil)
    #expect(book.articles(inQuestion: "nope").isEmpty)
}

@Test func citationsAreReadInSeveralForms() {
    #expect(BookSearch.citation("I-II q.94 a.2") == Citation(part: "I-II", question: 94, article: 2))
    #expect(BookSearch.citation("I-II, Q. 1, Art. 2") == Citation(part: "I-II", question: 1, article: 2))
    #expect(BookSearch.citation("i-ii 1 2") == Citation(part: "I-II", question: 1, article: 2))
    #expect(BookSearch.citation("III q1") == Citation(part: "III", question: 1, article: nil))
    #expect(BookSearch.citation("II-II question 23 article 1") == Citation(part: "II-II", question: 23, article: 1))
    #expect(BookSearch.citation("I q.2 a.3") == Citation(part: "I", question: 2, article: 3))
}

@Test func ordinaryWordsAreNotCitations() {
    #expect(BookSearch.citation("I am") == nil)
    #expect(BookSearch.citation("happiness") == nil)
    #expect(BookSearch.citation("II 3") == nil)
    #expect(BookSearch.citation("") == nil)
}

@Test func searchByCitationFindsTheArticleOrTheQuestion() throws {
    let book = try makeBook()
    #expect(BookSearch.search("I-II q.1 a.2", in: book).map(\.articleID) == ["I-II.1.2"])
    #expect(BookSearch.search("I-II q1", in: book).map(\.articleID) == ["I-II.1.1", "I-II.1.2"])
    #expect(BookSearch.search("I-II q.9 a.1", in: book).isEmpty)
}

@Test func searchByWordGivesASnippet() throws {
    let book = try makeBook()
    let results = BookSearch.search("Beatitude", in: book)
    #expect(results.count == 1)
    #expect(results[0].articleID == "I-II.1.1")
    #expect(results[0].passageID == "I-II.1.1.answer")
    // Italic markers are removed, and long text is cut with an ellipsis on both sides.
    #expect(results[0].snippet.contains("the beatitude of man"))
    #expect(results[0].snippet.hasPrefix("…"))
    #expect(results[0].snippet.hasSuffix("…"))
    #expect(results[0].snippet.count < 110)
}

@Test func searchMatchesTitlesAndRespectsTheLimit() throws {
    let book = try makeBook()
    let wealth = BookSearch.search("wealth", in: book)
    #expect(wealth == [BookSearchResult(articleID: "I-II.2.1", passageID: nil, snippet: "")])
    #expect(BookSearch.search("e", in: book).isEmpty)
    #expect(BookSearch.search("  ", in: book).isEmpty)
    #expect(BookSearch.search("whether", in: book, limit: 2).count == 2)
    #expect(BookSearch.search("zzzz", in: book).isEmpty)
}

@MainActor
@Test func bookmarksToggleAndListNewestFirst() throws {
    let store = try UserStore(inMemory: true)
    #expect(try store.bookmarkIDs().isEmpty)
    #expect(try store.toggleBookmark("I-II.1", at: Date(timeIntervalSince1970: 1)) == true)
    #expect(try store.toggleBookmark("I-II.1.2", at: Date(timeIntervalSince1970: 2)) == true)
    #expect(try store.bookmarkIDs() == ["I-II.1.2", "I-II.1"])
    #expect(try store.isBookmarked("I-II.1"))
    #expect(try store.toggleBookmark("I-II.1", at: Date(timeIntervalSince1970: 3)) == false)
    #expect(try store.isBookmarked("I-II.1") == false)
    #expect(try store.bookmarkIDs() == ["I-II.1.2"])
    try store.eraseAll()
    #expect(try store.bookmarkIDs().isEmpty)
}
