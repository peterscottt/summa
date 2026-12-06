import Foundation
import Testing
@testable import SummaKit

private let a1 = "I-II.1.1"
private let a2 = "I-II.1.2"
private let a1Answer = "I-II.1.1.answer"
private let a1Objection1 = "I-II.1.1.obj1"
private let a2Answer = "I-II.1.2.answer"

private func question(_ id: String, article: String, type: QuizType, passage: String) -> QuizQuestion {
    QuizQuestion(
        id: id,
        articleID: article,
        type: type,
        prompt: "Prompt \(id)?",
        options: ["One", "Two", "Three"],
        correctIndex: 0,
        evidence: TextPointer(passageID: passage, start: 0, end: 3),
        why: "Because.",
        status: .draft,
        checker1: nil,
        checker2: nil,
        version: 1
    )
}

private func makeBundle() -> ContentBundle {
    ContentBundle(
        formatVersion: 1,
        contentVersion: "test",
        parts: [Part(id: "I-II", title: "First Part of the Second Part", order: 2)],
        treatises: [
            Treatise(id: "happiness", partID: "I-II", title: "Treatise on Happiness",
                     firstQuestion: 1, lastQuestion: 5, hasLessons: true),
        ],
        questions: [
            Question(id: "I-II.1", partID: "I-II", treatiseID: "happiness", number: 1,
                     title: "Of Man's Last End", articleCount: 8),
        ],
        articles: [
            Article(id: a1, questionID: "I-II.1", number: 1, title: "Article one", wordCount: 9, hasLesson: true),
            Article(id: a2, questionID: "I-II.1", number: 2, title: "Article two", wordCount: 5, hasLesson: true),
        ],
        passages: [
            // Deliberately out of reading order.
            Passage(id: a1Answer, articleID: a1, kind: .answer, number: nil, order: 2,
                    paragraphs: ["Man acts for an end.", "The end is the good."]),
            Passage(id: a1Objection1, articleID: a1, kind: .objection, number: 1, order: 1,
                    paragraphs: ["It seems not."]),
            Passage(id: a2Answer, articleID: a2, kind: .answer, number: nil, order: 1,
                    paragraphs: ["Every agent acts for an end."]),
        ],
        terms: [
            Term(id: "end", latin: "finis", english: "end",
                 definition: "That for the sake of which something is done.", example: nil,
                 sourceQuote: TextPointer(passageID: a1Answer, start: 0, end: 20), conceptID: nil),
        ],
        termOccurrences: [
            TermOccurrence(termID: "end", pointer: TextPointer(passageID: a1Answer, start: 16, end: 19)),
        ],
        articleKeyTerms: [ArticleKeyTerms(articleID: a1, termIDs: ["end"])],
        quizQuestions: [
            // Deliberately out of asking order.
            question("q1-argues", article: a1, type: .argues, passage: a1Answer),
            question("q1-says", article: a1, type: .says, passage: a1Answer),
            question("q1-means", article: a1, type: .means, passage: a1Answer),
            question("q2-says", article: a2, type: .says, passage: a2Answer),
            question("q2-means", article: a2, type: .means, passage: a2Answer),
            question("q2-argues", article: a2, type: .argues, passage: a2Answer),
        ],
        readingOrder: [
            ReadingOrderEntry(section: "happiness", order: 2, articleID: a2),
            ReadingOrderEntry(section: "happiness", order: 1, articleID: a1),
        ]
    )
}

private func loadError(_ bundle: ContentBundle) -> ContentError? {
    do {
        _ = try ContentStore(bundle: bundle)
        return nil
    } catch {
        return error as? ContentError
    }
}

@Test func validBundleLoadsAndSorts() throws {
    let store = try ContentStore(bundle: makeBundle())
    #expect(store.passages(forArticle: a1).map(\.id) == [a1Objection1, a1Answer])
    #expect(store.quiz(forArticle: a1).map(\.type) == [.says, .means, .argues])
    #expect(store.keyTerms(forArticle: a1).map(\.id) == ["end"])
    #expect(store.keyTerms(forArticle: a2).isEmpty)
    #expect(store.lessonArticles(section: "happiness").map(\.id) == [a1, a2])
}

@Test func jsonRoundTrip() throws {
    let bundle = makeBundle()
    let data = try JSONEncoder().encode(bundle)
    let store = try ContentStore.load(data: data)
    #expect(store.bundle == bundle)
}

@Test func pointersResolveToRealText() throws {
    let store = try ContentStore(bundle: makeBundle())
    #expect(try store.text(at: TextPointer(passageID: a1Answer, start: 0, end: 20)) == "Man acts for an end.")
    #expect(try store.text(at: TextPointer(passageID: a1Answer, start: 21, end: 41)) == "The end is the good.")
    #expect(try store.text(at: TextPointer(passageID: a1Answer, start: 16, end: 19)) == "end")
}

@Test func pointerOffsetsCountUnicodeScalars() throws {
    var bundle = makeBundle()
    bundle.passages[2].paragraphs = ["Beatitudo \u{00E9}st finis."]
    let store = try ContentStore(bundle: bundle)
    #expect(try store.text(at: TextPointer(passageID: a2Answer, start: 10, end: 13)) == "\u{00E9}st")
}

@Test func badPointerFailsLoading() {
    var bundle = makeBundle()
    bundle.quizQuestions[0].evidence = TextPointer(passageID: a1Answer, start: 0, end: 999)
    #expect(loadError(bundle) == .badPointer("I-II.1.1.answer [0, 999)"))
}

@Test func pointerToUnknownPassageFailsLoading() {
    var bundle = makeBundle()
    bundle.termOccurrences[0].pointer.passageID = "nope"
    #expect(loadError(bundle) == .missingReference("passage nope"))
}

@Test func fourOptionsFailLoading() {
    var bundle = makeBundle()
    bundle.quizQuestions[0].options.append("Four")
    #expect(loadError(bundle) == .badQuiz("q1-argues: needs exactly 3 options"))
}

@Test func lessonArticleNeedsOneQuestionOfEachType() {
    var bundle = makeBundle()
    bundle.quizQuestions[0].status = .retired
    #expect(loadError(bundle) == .badQuiz("I-II.1.1: needs one live question of each type"))
}

@Test func missingArticleFailsLoading() {
    var bundle = makeBundle()
    bundle.passages[1].articleID = "nope"
    #expect(loadError(bundle) == .missingReference("article nope"))
}

@Test func duplicateIDFailsLoading() {
    var bundle = makeBundle()
    bundle.articles.append(bundle.articles[0])
    #expect(loadError(bundle) == .duplicateID("article I-II.1.1"))
}

@Test func unsupportedFormatFailsLoading() {
    var bundle = makeBundle()
    bundle.formatVersion = 2
    #expect(loadError(bundle) == .unsupportedFormat(2))
}

@Test func nextArticleSkipsFinished() throws {
    let store = try ContentStore(bundle: makeBundle())
    #expect(store.nextArticle(section: "happiness", finished: [])?.id == a1)
    #expect(store.nextArticle(section: "happiness", finished: [a1])?.id == a2)
    #expect(store.nextArticle(section: "happiness", finished: [a1, a2]) == nil)
}

// MARK: Concepts

private func willTerm() -> Term {
    Term(id: "will", latin: "voluntas", english: "will", definition: "d", example: nil, sourceQuote: nil, conceptID: nil)
}

@Test func conceptsAreLookedUpByBranchAndUse() throws {
    var bundle = makeBundle()
    bundle.terms.append(willTerm())
    bundle.concepts = [
        Concept(id: "end", branch: "Action", parentIDs: []),
        Concept(id: "will", branch: "Action", parentIDs: ["end"]),
    ]
    let store = try ContentStore(bundle: bundle)
    #expect(store.branches == ["Action"])
    #expect(store.concepts(inBranch: "Action").map(\.id) == ["end", "will"])
    #expect(store.concepts(inBranch: "Law").isEmpty)
    #expect(store.children(ofConcept: "end").map(\.id) == ["will"])
    #expect(store.concept("will")?.parentIDs == ["end"])
    #expect(store.term("will")?.latin == "voluntas")
    #expect(store.uses(ofConcept: "end").map(\.id) == [a1])
    #expect(store.uses(ofConcept: "will").isEmpty)
}

@Test func conceptsRoundTripThroughJSON() throws {
    var bundle = makeBundle()
    bundle.concepts = [Concept(id: "end", branch: "Action", parentIDs: [])]
    let store = try ContentStore.load(data: try JSONEncoder().encode(bundle))
    #expect(store.bundle.concepts == bundle.concepts)
}

@Test func aConceptMustBeATermWithKnownParents() {
    var bundle = makeBundle()
    bundle.concepts = [Concept(id: "nope", branch: "Action", parentIDs: [])]
    #expect(loadError(bundle) == .missingReference("term nope"))

    bundle.concepts = [Concept(id: "end", branch: "Action", parentIDs: ["ghost"])]
    #expect(loadError(bundle) == .missingReference("concept ghost"))
}

@Test func conceptsCannotBuildOnThemselves() {
    var bundle = makeBundle()
    bundle.terms.append(willTerm())
    bundle.concepts = [
        Concept(id: "end", branch: "Action", parentIDs: ["will"]),
        Concept(id: "will", branch: "Action", parentIDs: ["end"]),
    ]
    #expect(loadError(bundle) == .badConcept("cycle through end"))
}
