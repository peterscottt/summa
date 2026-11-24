import Foundation
import Testing
@testable import SummaKit

/// Loads the real `Content/content.json` from the repo, so a broken pointer,
/// reference or quiz in shipped content fails the test run.
private func shippedContentURL() -> URL {
    URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent()  // SummaKitTests
        .deletingLastPathComponent()  // Tests
        .deletingLastPathComponent()  // SummaKit
        .deletingLastPathComponent()  // repo root
        .appendingPathComponent("Content/content.json")
}

@Test func shippedContentLoadsAndEveryQuoteResolves() throws {
    let store = try ContentStore.load(url: shippedContentURL())
    let lessons = store.lessonArticles(section: "happiness")
    #expect(!lessons.isEmpty)
    for article in lessons {
        #expect(store.quiz(forArticle: article.id).count == 3)
        #expect(!store.keyTerms(forArticle: article.id).isEmpty)
        for question in store.quiz(forArticle: article.id) {
            #expect(try !store.text(at: question.evidence).isEmpty)
        }
    }
}

@Test func firstLessonEvidenceIsTheRealSentence() throws {
    let store = try ContentStore.load(url: shippedContentURL())
    let says = try #require(store.quiz(forArticle: "I-II.1.1").first)
    #expect(try store.text(at: says.evidence) == "Therefore all human actions must be for an end.")
}
