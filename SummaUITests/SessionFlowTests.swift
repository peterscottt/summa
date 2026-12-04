import XCTest

/// End-to-end checks of the daily session, driven through the real UI.
///
/// The app is launched with testing arguments (see `AppModel.live`):
/// `-resetStore YES`, `-clockSpeed N`, `-summaNow yyyy-MM-ddTHH:mm:ss`.
@MainActor
final class SessionFlowTests: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
    }

    // MARK: Helpers

    private func launch(reset: Bool, clockSpeed: Int = 1, now: String? = nil) {
        var arguments = ["-clockSpeed", "\(clockSpeed)", "-skipSignup", "YES"]
        if reset { arguments += ["-resetStore", "YES"] }
        if let now { arguments += ["-summaNow", now] }
        app.launchArguments = arguments + ["-localStore", "YES"]
        app.launch()
        XCTAssertTrue(app.staticTexts["todayLabel"].waitForExistence(timeout: 10) || app.staticTexts["More is coming."].exists)
    }

    private var primary: XCUIElement { app.buttons["primaryButton"] }

    /// From Today: open setup, set minutes and an intention, and begin.
    private func begin(minutes: Int) {
        app.buttons["todayButton"].tap()
        XCTAssertTrue(primary.waitForExistence(timeout: 5))
        let bar = app.otherElements["minutesBar"]
        XCTAssertTrue(bar.waitForExistence(timeout: 5))
        bar.coordinate(withNormalizedOffset: CGVector(dx: CGFloat(minutes) / 60, dy: 0.25)).tap()
        typeIntention("patience")
        XCTAssertTrue(primary.isEnabled)
        primary.tap()
    }

    /// Focuses the intention field, waiting for the keyboard, and types into it.
    private func typeIntention(_ text: String) {
        let field = app.textFields["intentionField"]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        for _ in 0..<3 {
            field.tap()
            if app.keyboards.firstMatch.waitForExistence(timeout: 3) { break }
        }
        // Typing through the app, not the field: after a relaunch XCUITest can
        // lose track of the field's focus even though the keyboard is up.
        app.typeText(text)
    }

    private enum Stop { case handoff, done, quizFeedback }

    /// Taps through the current article. `answers` are option indexes for the
    /// three questions. Stops at the hand-off or done screen, or right after the
    /// first answer is checked when `stopAtFirstFeedback` is set.
    @discardableResult
    private func walkArticle(answers: [Int] = [0, 0, 0], stopAtFirstFeedback: Bool = false) -> Stop {
        var question = 0
        for _ in 0..<120 {
            // On a reading page the button only appears at the end: scroll until it does.
            if !primary.waitForExistence(timeout: 1) {
                app.swipeUp()
                continue
            }
            let label = primary.label
            switch label {
            case "Next article":
                return .handoff
            case "Continue":
                return .done
            case "Check":
                app.buttons["option-\(answers[min(question, answers.count - 1)])"].tap()
                primary.tap()
                question += 1
                XCTAssertTrue(app.staticTexts["verdict"].waitForExistence(timeout: 5))
                if stopAtFirstFeedback { return .quizFeedback }
            default:
                if primary.isEnabled {
                    primary.tap()
                } else {
                    app.swipeUp()
                }
            }
            // Let the next screen settle.
            usleep(350_000)
        }
        XCTFail("Article did not finish")
        return .done
    }

    private func handoffMinutes() -> Int {
        let element = app.staticTexts["handoffMinutes"]
        XCTAssertTrue(element.waitForExistence(timeout: 5))
        return Int(element.label.split(separator: " ").first ?? "") ?? -1
    }

    // MARK: Tests

    func testBeginStaysLockedUntilMinutesAndIntentionAreSet() {
        launch(reset: true)
        app.buttons["todayButton"].tap()
        XCTAssertTrue(primary.waitForExistence(timeout: 5))
        XCTAssertFalse(primary.isEnabled)
        // The pace chosen at signup is shown as a reminder; the minutes still start blank.
        XCTAssertEqual(app.staticTexts["paceGoal"].label, "Your goal is 15 minutes a day")

        app.otherElements["minutesBar"].coordinate(withNormalizedOffset: CGVector(dx: 10.0 / 60, dy: 0.25)).tap()
        XCTAssertFalse(primary.isEnabled, "Minutes alone must not unlock Begin")

        typeIntention("patience")
        XCTAssertTrue(primary.isEnabled)
    }

    func testSessionEndsAfterOneArticleWhenTimeIsUsedUp() {
        // The clock runs 200 times faster, so five minutes pass in under two seconds.
        launch(reset: true, clockSpeed: 200)
        begin(minutes: 5)

        // Reach the first question, answer it wrong, and check the feedback.
        XCTAssertEqual(walkArticle(answers: [0, 1, 1], stopAtFirstFeedback: true), .quizFeedback)
        XCTAssertEqual(app.staticTexts["verdict"].label, "Not quite")
        XCTAssertTrue(app.staticTexts["why"].exists)
        let evidence = app.descendants(matching: .any)["evidence"]
        XCTAssertTrue(evidence.exists)
        XCTAssertTrue(
            app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "Therefore all human actions must be for an end.")).firstMatch.exists,
            "Feedback must show the source line"
        )

        // The article still counts, and with the minutes used up the session is done.
        XCTAssertEqual(walkArticle(answers: [1, 1, 1]), .done)
        XCTAssertEqual(app.staticTexts["doneHeadline"].label.lowercased(), "article 1 read")
        XCTAssertFalse(app.staticTexts["sectionFinished"].exists)

        primary.tap()
        XCTAssertTrue(app.staticTexts["todayLabel"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["todayLabel"].label.lowercased(), "done today · next")
        XCTAssertTrue(app.staticTexts["1-day streak"].exists)
        XCTAssertEqual(app.buttons["todayButton"].label, "Keep reading")
    }

    func testReaderCanKeepReadingAfterTheSessionIsDone() {
        launch(reset: true, clockSpeed: 200)
        begin(minutes: 5)
        XCTAssertEqual(walkArticle(), .done)
        primary.tap()
        XCTAssertTrue(app.staticTexts["todayLabel"].waitForExistence(timeout: 5))

        // Keep reading goes straight into the next article, with no minutes or intention to set.
        app.buttons["todayButton"].tap()
        XCTAssertFalse(app.otherElements["minutesBar"].waitForExistence(timeout: 2))

        // Leaving halfway and relaunching: today is still done, and the article is picked up again.
        sleep(1)
        app.terminate()
        launch(reset: false, clockSpeed: 200)
        XCTAssertEqual(app.staticTexts["todayLabel"].label.lowercased(), "done today · next")
        XCTAssertTrue(app.staticTexts["1-day streak"].exists)
        XCTAssertEqual(app.buttons["todayButton"].label, "Continue")
        app.buttons["todayButton"].tap()

        // One extra article, then Done again. The streak is still one day.
        XCTAssertEqual(walkArticle(), .done)
        XCTAssertEqual(app.staticTexts["doneHeadline"].label.lowercased(), "2 articles read")
        primary.tap()
        XCTAssertTrue(app.staticTexts["todayLabel"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["todayLabel"].label.lowercased(), "done today · next")
        XCTAssertTrue(app.staticTexts["1-day streak"].exists)
        XCTAssertEqual(app.buttons["todayButton"].label, "Keep reading")
    }

    func testReaderIsHandedToTheNextArticleWhenTimeIsLeft() {
        launch(reset: true)
        begin(minutes: 60)

        XCTAssertEqual(walkArticle(), .handoff)
        XCTAssertEqual(app.staticTexts["handoffCount"].label.lowercased(), "1 article read")
        primary.tap()

        XCTAssertEqual(walkArticle(), .handoff)
        XCTAssertEqual(app.staticTexts["handoffCount"].label.lowercased(), "2 articles read")
    }

    func testClockPausesInTheBackground() {
        // One real second is ten session seconds, so a minute passes every 6 seconds.
        launch(reset: true, clockSpeed: 10)
        begin(minutes: 60)
        XCTAssertEqual(walkArticle(), .handoff)
        let before = handoffMinutes()

        XCUIDevice.shared.press(.home)
        sleep(30)
        app.activate()
        XCTAssertTrue(primary.waitForExistence(timeout: 5))
        let afterBackground = handoffMinutes()
        XCTAssertGreaterThanOrEqual(afterBackground, before - 1, "Thirty seconds in the background must not cost five minutes")

        sleep(15)
        XCTAssertLessThanOrEqual(handoffMinutes(), afterBackground - 1, "The clock must run again in the foreground")
    }

    func testSessionResumesAtTheSameStepAfterTheAppIsKilled() {
        launch(reset: true)
        begin(minutes: 5)
        XCTAssertEqual(walkArticle(stopAtFirstFeedback: true), .quizFeedback)
        XCTAssertTrue(app.staticTexts["1 of 3"].exists)
        // Give the save a moment, then kill the app.
        sleep(1)
        app.terminate()

        launch(reset: false)
        XCTAssertEqual(app.buttons["todayButton"].label, "Continue")
        app.buttons["todayButton"].tap()
        XCTAssertTrue(app.staticTexts["verdict"].waitForExistence(timeout: 5), "Should reopen on the same feedback screen")
        XCTAssertTrue(app.staticTexts["1 of 3"].exists)
        XCTAssertEqual(primary.label, "Next")
    }

    func testMissedQuestionsComeBackAtTheStartOfTheNextSession() {
        // Day one: answer all three questions wrong. (Right options are 1, 2, 2.)
        launch(reset: true, clockSpeed: 200, now: "2026-11-24T22:00:00")
        begin(minutes: 5)
        XCTAssertEqual(walkArticle(answers: [0, 0, 0]), .done)
        sleep(1)
        app.terminate()

        // Day two: the missed questions are asked first, and do not block the reading.
        launch(reset: false, clockSpeed: 200, now: "2026-11-25T10:00:00")
        begin(minutes: 5)
        let label = app.descendants(matching: .any)["quizLabel"]
        XCTAssertTrue(label.waitForExistence(timeout: 5))
        XCTAssertTrue(label.label.lowercased().contains("from last time"), label.label)
        XCTAssertTrue(label.label.contains("1 of 3"), label.label)

        // The three were missed at the same moment, so they come back in id order:
        // argues, means, says. Their right options are 2, 2 and 1.
        app.buttons["option-2"].tap()
        primary.tap()
        XCTAssertTrue(app.staticTexts["verdict"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["verdict"].label, "Right")

        // Finish the other two review questions and the day's article.
        XCTAssertEqual(walkArticle(answers: [2, 1, 0, 0, 0]), .done)
        XCTAssertEqual(app.staticTexts["doneHeadline"].label.lowercased(), "article 2 read")
    }

    func testANewDayStartsAtThreeInTheMorning() {
        launch(reset: true, clockSpeed: 200, now: "2026-11-24T22:00:00")
        begin(minutes: 5)
        XCTAssertEqual(walkArticle(), .done)
        sleep(1)
        app.terminate()

        // 2:59 AM still belongs to the day before.
        launch(reset: false, now: "2026-11-25T02:59:00")
        XCTAssertEqual(app.staticTexts["todayLabel"].label.lowercased(), "done today · next")
        XCTAssertEqual(app.buttons["todayButton"].label, "Keep reading")
        app.terminate()

        // 3:00 AM is a new day, with the next article ready.
        launch(reset: false, now: "2026-11-25T03:00:00")
        XCTAssertEqual(app.staticTexts["todayLabel"].label.lowercased(), "article 2")
        XCTAssertEqual(app.buttons["todayButton"].label, "Begin")
        XCTAssertTrue(app.staticTexts["1-day streak"].exists)
    }
}
