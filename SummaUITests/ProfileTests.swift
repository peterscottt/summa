import XCTest

/// The display name at signup, and the Profile screen in Settings.
@MainActor
final class ProfileTests: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
    }

    private func launch(_ arguments: [String]) {
        app.launchArguments = arguments + ["-localStore", "YES"]
        app.launch()
    }

    /// Types the name on the first screen, then goes through Welcome and Pace to Today.
    private func signUp(name: String) {
        let nameField = app.textFields["nameField"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 10))
        nameField.tap()
        nameField.typeText(name)
        app.buttons["nameContinue"].tap()
        XCTAssertTrue(app.buttons["welcomeBegin"].waitForExistence(timeout: 10))
        app.buttons["welcomeBegin"].tap()
        XCTAssertTrue(app.buttons["paceDone"].waitForExistence(timeout: 5))
        app.buttons["paceDone"].tap()
        XCTAssertTrue(app.buttons["todayBack"].waitForExistence(timeout: 5))
    }

    private func openSettings() {
        XCTAssertTrue(app.buttons["todayBack"].waitForExistence(timeout: 10))
        app.buttons["todayBack"].tap()
        app.buttons["backLink"].tap()
        app.buttons["settingsButton"].tap()
        XCTAssertTrue(app.buttons["settingsProfile"].waitForExistence(timeout: 5))
    }

    private func openProfile() {
        app.buttons["settingsProfile"].tap()
        XCTAssertTrue(app.textFields["profileName"].waitForExistence(timeout: 5))
    }

    /// Replaces the text in the name field on the Profile screen.
    private func replaceName(with name: String) {
        let field = app.textFields["profileName"]
        field.tap()
        let current = (field.value as? String) ?? ""
        field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: current.count))
        field.typeText(name)
    }

    func testNewReaderIsAskedForANameBeforeWelcome() {
        launch(["-resetStore", "YES"])
        let nameField = app.textFields["nameField"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 10))
        XCTAssertFalse(app.buttons["nameContinue"].isEnabled)
        nameField.tap()
        nameField.typeText("Thomas")
        XCTAssertTrue(app.buttons["nameContinue"].isEnabled)
        app.buttons["nameContinue"].tap()
        XCTAssertTrue(app.buttons["welcomeBegin"].waitForExistence(timeout: 10))
        app.buttons["welcomeBegin"].tap()
        XCTAssertTrue(app.buttons["paceDone"].waitForExistence(timeout: 5))
        app.buttons["paceDone"].tap()
        XCTAssertTrue(app.buttons["todayButton"].waitForExistence(timeout: 5))

        // The name is asked for once.
        app.terminate()
        launch([])
        XCTAssertTrue(app.buttons["todayButton"].waitForExistence(timeout: 10))
        XCTAssertFalse(app.textFields["nameField"].exists)
    }

    func testEditingTheNameSavesAndCancelLeavesItAlone() {
        launch(["-resetStore", "YES"])
        signUp(name: "Thomas")
        openSettings()
        let row = app.buttons["settingsProfile"]
        XCTAssertTrue(row.label.contains("Thomas"), row.label)

        // Cancel leaves the name alone.
        openProfile()
        replaceName(with: "Albert")
        app.buttons["profileCancel"].tap()
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        XCTAssertTrue(row.label.contains("Thomas"), row.label)

        // Save keeps the new name.
        openProfile()
        replaceName(with: "Albert")
        app.buttons["profileSave"].tap()
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        XCTAssertTrue(row.label.contains("Albert"), row.label)

        // The name is saved: it survives a relaunch.
        app.terminate()
        launch([])
        openSettings()
        XCTAssertTrue(app.buttons["settingsProfile"].label.contains("Albert"), app.buttons["settingsProfile"].label)
    }

    func testSharingSwitchIsOffAtFirstAndIsRemembered() {
        launch(["-resetStore", "YES"])
        signUp(name: "Thomas")
        openSettings()
        openProfile()
        let share = app.buttons["profileShare"]
        XCTAssertEqual(share.value as? String, "Off")
        share.tap()
        XCTAssertEqual(share.value as? String, "On")
        app.buttons["profileSave"].tap()

        XCTAssertTrue(app.buttons["settingsProfile"].waitForExistence(timeout: 5))
        openProfile()
        XCTAssertEqual(app.buttons["profileShare"].value as? String, "On")
        app.buttons["profileCancel"].tap()

        // The choice is saved: it survives a relaunch.
        app.terminate()
        launch([])
        openSettings()
        openProfile()
        XCTAssertEqual(app.buttons["profileShare"].value as? String, "On")
    }
}
