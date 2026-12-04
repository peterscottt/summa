import XCTest

/// Takes a screenshot of every main screen, for checking large text sizes by eye.
/// It is a tool, not a check: it is skipped unless a folder is given.
///
///     xcrun simctl ui <id> content_size accessibility-large
///     TEST_RUNNER_SUMMA_SCREENSHOT_DIR=/some/folder xcodebuild test ... \
///         -only-testing:SummaUITests/LargeTextScreenshots
///     xcrun simctl ui <id> content_size large
@MainActor
final class LargeTextScreenshots: XCTestCase {
    private let app = XCUIApplication()
    private var directory = ""

    override func setUp() async throws {
        continueAfterFailure = true
        guard let folder = ProcessInfo.processInfo.environment["SUMMA_SCREENSHOT_DIR"], !folder.isEmpty else {
            throw XCTSkip("Set TEST_RUNNER_SUMMA_SCREENSHOT_DIR to a folder to take screenshots.")
        }
        directory = folder.hasSuffix("/") ? folder : folder + "/"
        do {
            try FileManager.default.createDirectory(atPath: directory, withIntermediateDirectories: true)
        } catch {
            print("😡 ERROR: Could not make the screenshot folder \(directory). \(error.localizedDescription)")
        }
    }

    private var primary: XCUIElement { app.buttons["primaryButton"] }

    private func shot(_ name: String) {
        usleep(700_000)
        let data = XCUIScreen.main.screenshot().pngRepresentation
        do {
            try data.write(to: URL(fileURLWithPath: directory + name + ".png"))
        } catch {
            print("😡 ERROR: Could not save the screenshot \(name). \(error.localizedDescription)")
        }
    }

    private func settle() { usleep(500_000) }

    func testCaptureScreens() {
        app.launchArguments = ["-resetStore", "YES", "-skipSignup", "YES", "-clockSpeed", "200", "-localStore", "YES"]
        app.launch()
        XCTAssertTrue(app.staticTexts["todayLabel"].waitForExistence(timeout: 10))
        shot("01-today")

        app.buttons["todayButton"].tap()
        XCTAssertTrue(primary.waitForExistence(timeout: 5))
        let bar = app.otherElements["minutesBar"]
        XCTAssertTrue(bar.waitForExistence(timeout: 5))
        // At large sizes the bar sits under the pinned Begin button until the page is scrolled.
        if bar.frame.maxY > 600 { app.swipeUp(); usleep(800_000) }
        let window = app.windows.firstMatch.frame
        let target = app.windows.firstMatch.coordinate(withNormalizedOffset: CGVector(
            dx: (bar.frame.minX + bar.frame.width * 5.0 / 60) / window.width,
            dy: (bar.frame.minY + 14) / window.height))
        target.tap()
        usleep(500_000)
        let field = app.textFields["intentionField"]
        for _ in 0..<3 {
            field.tap()
            if app.keyboards.firstMatch.waitForExistence(timeout: 3) { break }
        }
        app.typeText("patience")
        shot("02-setup")
        primary.tap()

        // Term card.
        XCTAssertTrue(primary.waitForExistence(timeout: 5))
        shot("03-termCard")
        var captured = Set<String>()
        var question = 0
        for _ in 0..<120 {
            // On a reading page the button only appears at the end: scroll until it does.
            if !primary.waitForExistence(timeout: 1) {
                app.swipeUp()
                continue
            }
            let label = primary.label
            let step = app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH 'Step '")).firstMatch
            let stepLabel = step.exists ? step.label : ""
            if label == "Continue" {
                shot("08-done")
                primary.tap()
                break
            } else if label == "Check" {
                if !captured.contains("quiz") {
                    captured.insert("quiz")
                    shot("06-quiz")
                }
                app.buttons["option-0"].tap()
                primary.tap()
                question += 1
                XCTAssertTrue(app.staticTexts["verdict"].waitForExistence(timeout: 5))
                if !captured.contains("feedback") {
                    captured.insert("feedback")
                    shot("07-feedback")
                }
            } else if stepLabel.contains("Objections"), !captured.contains("objections") {
                captured.insert("objections")
                shot("04-objections")
                continue
            } else if stepLabel.contains("Answer"), !captured.contains("answer") {
                captured.insert("answer")
                shot("05-answer")
                continue
            } else if primary.isEnabled {
                primary.tap()
            } else {
                app.swipeUp()
            }
            usleep(350_000)
        }

        // Book.
        XCTAssertTrue(app.staticTexts["todayLabel"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["tab-book"].waitForExistence(timeout: 5))
        sleep(1)
        app.buttons["tab-book"].tap()
        XCTAssertTrue(app.staticTexts["Summa Theologiae"].waitForExistence(timeout: 5))
        shot("09-bookContents")
        app.buttons["question-I-II.1"].tap()
        XCTAssertTrue(app.buttons["article-I-II.1.1"].waitForExistence(timeout: 5))
        shot("10-bookQuestion")
        app.buttons["article-I-II.1.1"].tap()
        XCTAssertTrue(app.buttons["textSize"].waitForExistence(timeout: 5))
        shot("11-bookArticle")
        app.buttons["backLink"].tap()
        settle()
        app.buttons["backLink"].tap()
        settle()

        // Map: treatise, wall, settings.
        app.buttons["tab-map"].tap()
        XCTAssertTrue(app.buttons["todayBack"].waitForExistence(timeout: 5) || app.buttons["openTreatise"].exists)
        if app.buttons["todayBack"].exists {
            app.buttons["todayBack"].tap()
        } else {
            app.buttons["openTreatise"].tap()
        }
        XCTAssertTrue(app.buttons["treatiseQuestion-I-II.1"].waitForExistence(timeout: 5))
        shot("12-treatise")
        app.buttons["backLink"].tap()
        XCTAssertTrue(app.staticTexts["mapProgress"].waitForExistence(timeout: 5))
        shot("13-mapWall")
        app.buttons["settingsButton"].tap()
        XCTAssertTrue(app.buttons["settingsTextSize"].waitForExistence(timeout: 5))
        shot("14-settings")
        app.buttons["backLink"].tap()
        settle()

        // Mastery.
        app.buttons["tab-mastery"].tap()
        XCTAssertTrue(app.staticTexts["masterySummary"].waitForExistence(timeout: 5))
        shot("15-masteryTree")
        app.buttons["concept-will"].tap()
        app.buttons["conceptCard"].tap()
        XCTAssertTrue(app.staticTexts["conceptSummary"].waitForExistence(timeout: 5))
        shot("16-conceptPage")
    }
}
