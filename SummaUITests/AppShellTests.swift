import XCTest

/// Signup, the Map tab and Settings.
@MainActor
final class AppShellTests: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
    }

    private func launch(_ arguments: [String]) {
        app.launchArguments = arguments + ["-localStore", "YES"]
        app.launch()
    }

    func testFirstLaunchGoesThroughWelcomeAndPaceOnce() {
        launch(["-resetStore", "YES"])
        let nameField = app.textFields["nameField"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 10))
        XCTAssertFalse(app.buttons["nameContinue"].isEnabled)
        nameField.tap()
        nameField.typeText("Thomas")
        app.buttons["nameContinue"].tap()
        XCTAssertTrue(app.buttons["welcomeBegin"].waitForExistence(timeout: 10))
        XCTAssertFalse(app.buttons["todayButton"].isHittable, "Today must not be reachable under the welcome screen")
        app.buttons["welcomeBegin"].tap()

        let estimate = app.staticTexts["finishEstimate"]
        XCTAssertTrue(estimate.waitForExistence(timeout: 5))
        XCTAssertTrue(estimate.label.hasPrefix("About "), estimate.label)
        let before = estimate.label
        // A faster pace finishes sooner.
        app.otherElements["minutesBar"].coordinate(withNormalizedOffset: CGVector(dx: 0.95, dy: 0.25)).tap()
        XCTAssertNotEqual(estimate.label, before)
        app.buttons["paceDone"].tap()

        XCTAssertTrue(app.buttons["todayButton"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.buttons["todayButton"].label, "Begin")

        // Signup is shown once.
        app.terminate()
        launch([])
        XCTAssertTrue(app.buttons["todayButton"].waitForExistence(timeout: 10))
        XCTAssertFalse(app.buttons["welcomeBegin"].exists)
    }

    func testMapLeadsFromTheWallToTodaysQuestion() {
        launch(["-resetStore", "YES", "-skipSignup", "YES"])
        XCTAssertTrue(app.buttons["todayBack"].waitForExistence(timeout: 10))
        app.buttons["todayBack"].tap()

        // The treatise lists its five questions.
        XCTAssertTrue(app.buttons["treatiseQuestion-I-II.1"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["treatiseQuestion-I-II.5"].exists)
        app.buttons["backLink"].tap()

        // The wall shows progress for the treatise.
        let progress = app.staticTexts["mapProgress"]
        XCTAssertTrue(progress.waitForExistence(timeout: 5))
        XCTAssertEqual(progress.label, "0% of this treatise read")
        app.buttons["openTreatise"].tap()

        // Today's question opens the question screen with Begin.
        app.buttons["treatiseQuestion-I-II.1"].tap()
        XCTAssertTrue(app.buttons["todayButton"].waitForExistence(timeout: 5))

        // Any other question opens in the Book, where reading does not count.
        app.buttons["todayBack"].tap()
        app.buttons["treatiseQuestion-I-II.3"].tap()
        XCTAssertTrue(app.buttons["article-I-II.3.1"].waitForExistence(timeout: 5))
    }

    func testSettingsChangeTextSizeAndPace() {
        launch(["-resetStore", "YES", "-skipSignup", "YES"])
        XCTAssertTrue(app.buttons["todayBack"].waitForExistence(timeout: 10))
        app.buttons["todayBack"].tap()
        app.buttons["backLink"].tap()
        app.buttons["settingsButton"].tap()

        let textSize = app.buttons["settingsTextSize"]
        XCTAssertTrue(textSize.waitForExistence(timeout: 5))
        XCTAssertTrue(textSize.label.contains("Medium"), textSize.label)
        textSize.tap()
        XCTAssertTrue(textSize.label.contains("Large"), textSize.label)

        let pace = app.buttons["settingsPace"]
        XCTAssertTrue(pace.label.contains("15"), pace.label)
        pace.tap()
        XCTAssertTrue(app.buttons["paceDone"].waitForExistence(timeout: 5))
        app.otherElements["minutesBar"].coordinate(withNormalizedOffset: CGVector(dx: 0.95, dy: 0.25)).tap()
        app.buttons["paceDone"].tap()
        XCTAssertTrue(pace.waitForExistence(timeout: 5))
        XCTAssertFalse(pace.label.contains("15"), pace.label)

        // Settings are saved: they survive a relaunch.
        app.terminate()
        launch(["-skipSignup", "YES"])
        XCTAssertTrue(app.buttons["todayBack"].waitForExistence(timeout: 10))
        app.buttons["todayBack"].tap()
        app.buttons["backLink"].tap()
        app.buttons["settingsButton"].tap()
        XCTAssertTrue(app.buttons["settingsTextSize"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["settingsTextSize"].label.contains("Large"))
        XCTAssertFalse(app.buttons["settingsPace"].label.contains("15"))
    }
}
