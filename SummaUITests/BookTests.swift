import XCTest

/// The Book tab: browse, read, search and bookmark. Reading here never counts.
@MainActor
final class BookTests: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-resetStore", "YES", "-skipSignup", "YES", "-localStore", "YES"]
        app.launch()
        XCTAssertTrue(app.staticTexts["todayLabel"].waitForExistence(timeout: 10))
    }

    private func text(containing fragment: String) -> XCUIElement {
        app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", fragment)).firstMatch
    }

    func testBrowseToAnArticleAndReadIt() {
        app.buttons["tab-book"].tap()
        XCTAssertTrue(app.staticTexts["Summa Theologiae"].waitForExistence(timeout: 5))

        // The whole treatise is in the Book: five questions.
        XCTAssertTrue(app.buttons["question-I-II.1"].exists)
        XCTAssertTrue(app.buttons["question-I-II.5"].exists)

        app.buttons["question-I-II.1"].tap()
        XCTAssertTrue(app.buttons["article-I-II.1.8"].waitForExistence(timeout: 5))
        app.buttons["article-I-II.1.1"].tap()

        // The whole article is on one page: objections, answer and replies.
        XCTAssertTrue(text(containing: "It would seem that it does not belong to man").waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["tab-book"].exists, "The article page has no tab bar")
        app.swipeUp(velocity: .fast)
        app.swipeUp(velocity: .fast)
        app.swipeUp(velocity: .fast)
        XCTAssertTrue(text(containing: "imaginary end").waitForExistence(timeout: 5), "Reply 3 should be reachable by scrolling")

        // Text size steps up from 18 points.
        let size = app.buttons["textSize"]
        XCTAssertEqual(size.value as? String, "18 points")
        size.tap()
        XCTAssertEqual(size.value as? String, "20 points")

        // Reading in the Book does not count toward anything.
        app.buttons["backLink"].tap()
        app.buttons["backLink"].tap()
        app.buttons["tab-map"].tap()
        XCTAssertEqual(app.staticTexts["todayLabel"].label.lowercased(), "article 1")
        XCTAssertEqual(app.buttons["todayButton"].label, "Begin")
    }

    private func scrollToBottom(until element: XCUIElement) {
        var tries = 0
        while !(element.exists && element.isHittable) && tries < 12 {
            app.swipeUp(velocity: .fast)
            tries += 1
        }
        let hittable = NSPredicate(format: "exists == true AND hittable == true")
        let wait = XCTWaiter().wait(for: [expectation(for: hittable, evaluatedWith: element)], timeout: 5)
        XCTAssertEqual(wait, .completed)
    }

    func testNextAndPreviousAtTheBottomOfAnArticle() {
        app.buttons["tab-book"].tap()
        app.buttons["question-I-II.1"].tap()
        app.buttons["article-I-II.1.1"].tap()
        XCTAssertTrue(text(containing: "Belongs to Man").waitForExistence(timeout: 5))
        scrollToBottom(until: app.buttons["bookNext"])
        XCTAssertFalse(app.buttons["bookPrevious"].exists)
        app.buttons["bookNext"].tap()

        XCTAssertTrue(text(containing: "Rational Nature").waitForExistence(timeout: 5))
        XCTAssertTrue(text(containing: "It would seem that it is proper to the rational nature").waitForExistence(timeout: 5))
        scrollToBottom(until: app.buttons["bookPrevious"])
        app.buttons["bookPrevious"].tap()
        XCTAssertTrue(text(containing: "Belongs to Man").waitForExistence(timeout: 5))

        app.buttons["backLink"].tap()
        XCTAssertTrue(app.buttons["article-I-II.1.8"].waitForExistence(timeout: 5))
    }

    func testLastArticleLeadsToTheNextQuestion() {
        app.buttons["tab-book"].tap()
        app.buttons["question-I-II.1"].tap()
        app.buttons["article-I-II.1.8"].tap()
        scrollToBottom(until: app.buttons["bookNext"])
        XCTAssertTrue(app.buttons["bookNext"].label.contains("Question 2"))
        app.buttons["bookNext"].tap()
        XCTAssertTrue(app.buttons["article-I-II.2.1"].waitForExistence(timeout: 5))
    }

    func testSwipingMovesBetweenArticlesAndQuestions() {
        app.buttons["tab-book"].tap()
        app.buttons["question-I-II.1"].tap()
        app.buttons["article-I-II.1.1"].tap()
        XCTAssertTrue(text(containing: "Belongs to Man").waitForExistence(timeout: 5))
        app.swipeLeft()
        XCTAssertTrue(text(containing: "Rational Nature").waitForExistence(timeout: 5))
        app.swipeRight()
        XCTAssertTrue(text(containing: "Belongs to Man").waitForExistence(timeout: 5))

        app.buttons["backLink"].tap()
        XCTAssertTrue(app.buttons["article-I-II.1.8"].waitForExistence(timeout: 5))
        app.swipeLeft()
        XCTAssertTrue(app.buttons["article-I-II.2.1"].waitForExistence(timeout: 5))
    }

    func testSearchByCitationAndByWord() {
        app.buttons["tab-book"].tap()
        let field = app.textFields["bookSearch"]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        field.typeText("I-II q.1 a.2")
        XCTAssertEqual(app.staticTexts["searchCount"].label, "1 result")
        XCTAssertTrue(text(containing: "Rational Nature").exists)

        app.buttons["Clear search"].tap()
        field.typeText("archer")
        XCTAssertTrue(app.staticTexts["searchCount"].waitForExistence(timeout: 5))
        XCTAssertNotEqual(app.staticTexts["searchCount"].label, "Nothing found")
        XCTAssertTrue(text(containing: "archer").exists)

        app.buttons["Clear search"].tap()
        field.typeText("zzzzqq")
        XCTAssertEqual(app.staticTexts["searchCount"].label, "Nothing found")
    }

    func testBookmarksAppearOnTheContentsPage() {
        app.buttons["tab-book"].tap()
        app.buttons["question-I-II.2"].tap()
        let bookmark = app.buttons["bookmarkButton"]
        XCTAssertTrue(bookmark.waitForExistence(timeout: 5))
        XCTAssertEqual(bookmark.value as? String, "Off")
        bookmark.tap()
        XCTAssertEqual(bookmark.value as? String, "On")

        app.buttons["backLink"].tap()
        XCTAssertTrue(text(containing: "Part I-II · Question 2").waitForExistence(timeout: 5))

        // Tapping the bookmark again removes it.
        app.buttons["question-I-II.2"].tap()
        app.buttons["bookmarkButton"].tap()
        app.buttons["backLink"].tap()
        XCTAssertFalse(text(containing: "Part I-II · Question 2").waitForExistence(timeout: 2))
    }
}
