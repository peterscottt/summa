import XCTest

/// The Mastery tab: the skill tree fills in only by finishing lessons.
@MainActor
final class MasteryTests: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
    }

    private var primary: XCUIElement { app.buttons["primaryButton"] }

    func testConceptsAreLockedUntilTheirArticleIsRead() {
        app.launchArguments = ["-resetStore", "YES", "-skipSignup", "YES", "-clockSpeed", "200", "-localStore", "YES"]
        app.launch()
        XCTAssertTrue(app.buttons["tab-mastery"].waitForExistence(timeout: 10))
        app.buttons["tab-mastery"].tap()

        // Nothing is met before any lesson is finished.
        let summary = app.staticTexts["masterySummary"]
        XCTAssertTrue(summary.waitForExistence(timeout: 5))
        XCTAssertEqual(summary.label, "0 concepts met · 0 mastered")
        XCTAssertTrue(app.buttons["concept-end"].label.contains("Locked"), app.buttons["concept-end"].label)

        // Open a concept: it shows what it leads to and where it is used.
        app.buttons["concept-will"].tap()
        app.buttons["conceptCard"].tap()
        XCTAssertTrue(app.staticTexts["conceptSummary"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["conceptSummary"].label.hasPrefix("Locked"))
        XCTAssertTrue(app.buttons["lineage-end"].exists, "Will builds on End")
        XCTAssertTrue(app.buttons["lineage-rational-nature"].exists, "Will leads to Rational nature")
        XCTAssertTrue(app.buttons["use-I-II.1.1"].exists)
        app.buttons["backLink"].tap()

        // Finish the first article as a lesson.
        app.buttons["tab-map"].tap()
        app.buttons["todayButton"].tap()
        XCTAssertTrue(primary.waitForExistence(timeout: 5))
        app.otherElements["minutesBar"].coordinate(withNormalizedOffset: CGVector(dx: 5.0 / 60, dy: 0.25)).tap()
        let field = app.textFields["intentionField"]
        for _ in 0..<3 {
            field.tap()
            if app.keyboards.firstMatch.waitForExistence(timeout: 3) { break }
        }
        app.typeText("patience")
        primary.tap()
        finishArticle()
        primary.tap()
        // Wait for the lesson to slide away before using the tab bar.
        XCTAssertTrue(app.staticTexts["todayLabel"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["tab-mastery"].waitForExistence(timeout: 5))
        sleep(1)

        // The article's three key terms are now met. The second article's are still locked.
        app.buttons["tab-mastery"].tap()
        XCTAssertTrue(summary.waitForExistence(timeout: 5))
        XCTAssertEqual(summary.label, "3 concepts met · 0 mastered")
        XCTAssertTrue(app.buttons["concept-end"].label.contains("Met"), app.buttons["concept-end"].label)
        XCTAssertTrue(app.buttons["concept-final-cause"].label.contains("Locked"))
    }

    private func finishArticle() {
        for _ in 0..<120 {
            // On a reading page the button only appears at the end: scroll until it does.
            if !primary.waitForExistence(timeout: 1) {
                app.swipeUp()
                continue
            }
            switch primary.label {
            case "Continue", "Next article":
                return
            case "Check":
                app.buttons["option-0"].tap()
                primary.tap()
                XCTAssertTrue(app.staticTexts["verdict"].waitForExistence(timeout: 5))
            default:
                if primary.isEnabled {
                    primary.tap()
                } else {
                    app.swipeUp()
                }
            }
            usleep(350_000)
        }
        XCTFail("Article did not finish")
    }
}
