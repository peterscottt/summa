import XCTest

/// Signing in, signing out, and each reader seeing only their own data.
/// These tests talk to the Firebase Local Emulator on this Mac, never the real project.
@MainActor
final class AccountFlowTests: XCTestCase {
    private var app: XCUIApplication!

    /// Only ever sent to the emulator on this Mac.
    private let password = "emulator-only-pass"

    override func setUp() async throws {
        continueAfterFailure = false
        // Any answer from the emulator means it is up; an error means it is down.
        do {
            let address = try XCTUnwrap(URL(string: "http://127.0.0.1:9099/"))
            _ = try await URLSession.shared.data(from: address)
        } catch {
            print("😡 ERROR: Could not reach the emulator. \(error)")
            throw XCTSkip("The Firebase Local Emulator is not running. Start it with: firebase emulators:start --only auth,firestore --project demo-summa")
        }
        app = XCUIApplication()
    }

    private func launch(reset: Bool) {
        var arguments = ["-firebaseEmulator", "YES", "-skipSignup", "YES"]
        if reset {
            arguments += ["-resetStore", "YES"]
        }
        app.launchArguments = arguments
        app.launch()
    }

    private func newEmail() -> String {
        return "reader-\(UUID().uuidString.prefix(8).lowercased())@example.com"
    }

    private func fillLogin(email: String) {
        let emailField = app.textFields["loginEmail"]
        XCTAssertTrue(emailField.waitForExistence(timeout: 15))
        emailField.tap()
        emailField.typeText(email)
        let passwordField = app.secureTextFields["loginPassword"]
        passwordField.tap()
        passwordField.typeText(password)
    }

    /// Creates a new account and waits until the app shows Today.
    private func createAccount(email: String) {
        fillLogin(email: email)
        app.buttons["loginCreateAccount"].tap()
        XCTAssertTrue(app.buttons["todayButton"].waitForExistence(timeout: 15))
        dismissSavePasswordPrompt()
    }

    /// After a sign-in, iOS itself may ask "Save Password?". The app cannot be
    /// tapped until that is answered, so the test answers "Not Now".
    private func dismissSavePasswordPrompt() {
        let notNow = app.buttons["Not Now"]
        if notNow.waitForExistence(timeout: 4) {
            // The prompt slides in, and a tap that lands while it is still moving
            // is ignored. So tap, check it went away, and tap again if it did not.
            var tries = 0
            while notNow.exists && tries < 4 {
                notNow.tap()
                _ = notNow.waitForNonExistence(timeout: 3)
                tries += 1
            }
            XCTAssertFalse(notNow.exists, "The Save Password prompt would not go away")
            // The app ignores taps until the prompt has fully gone.
            sleep(1)
            return
        }
        // On some iOS versions the prompt belongs to the system, not the app.
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let systemNotNow = springboard.buttons["Not Now"]
        if systemNotNow.exists {
            systemNotNow.tap()
        }
    }

    private func signIn(email: String) {
        fillLogin(email: email)
        app.buttons["loginSignIn"].tap()
        XCTAssertTrue(app.buttons["todayButton"].waitForExistence(timeout: 15))
        dismissSavePasswordPrompt()
    }

    private func openSettings() {
        XCTAssertTrue(app.buttons["todayBack"].waitForExistence(timeout: 10))
        app.buttons["todayBack"].tap()
        XCTAssertTrue(app.buttons["backLink"].waitForExistence(timeout: 5))
        app.buttons["backLink"].tap()
        XCTAssertTrue(app.buttons["settingsButton"].waitForExistence(timeout: 5))
        app.buttons["settingsButton"].tap()
    }

    /// From Today: opens Settings, then signs out.
    private func signOut() {
        openSettings()
        tapSignOut()
    }

    /// With Settings already open: signs out and waits for the sign-in screen.
    private func tapSignOut() {
        let button = app.buttons["settingsSignOut"]
        if !button.waitForExistence(timeout: 5) || !button.isHittable {
            app.swipeUp()
        }
        button.tap()
        XCTAssertTrue(app.textFields["loginEmail"].waitForExistence(timeout: 15))
    }

    func testWrongSignInShowsAlertThenCreateAccountSignOutAndSignIn() {
        launch(reset: true)
        let email = newEmail()
        fillLogin(email: email)
        app.buttons["loginSignIn"].tap()
        let alert = app.alerts["Could not sign in"]
        XCTAssertTrue(alert.waitForExistence(timeout: 10))
        alert.buttons["OK"].tap()

        app.buttons["loginCreateAccount"].tap()
        XCTAssertTrue(app.buttons["todayButton"].waitForExistence(timeout: 15))
        dismissSavePasswordPrompt()
        signOut()
        signIn(email: email)
    }

    func testDeleteAccountErasesTheAccount() {
        launch(reset: true)
        let email = newEmail()
        createAccount(email: email)
        openSettings()

        // Give the reader some saved data.
        let textSize = app.buttons["settingsTextSize"]
        XCTAssertTrue(textSize.waitForExistence(timeout: 5))
        textSize.tap()
        sleep(2)

        let deleteRow = app.buttons["settingsDeleteAccount"]
        if !deleteRow.waitForExistence(timeout: 5) || !deleteRow.isHittable {
            app.swipeUp()
        }
        deleteRow.tap()

        // Cancel first: nothing should change.
        let alert = app.alerts["Delete your account?"]
        XCTAssertTrue(alert.waitForExistence(timeout: 5))
        alert.buttons["Cancel"].tap()
        XCTAssertTrue(deleteRow.exists)

        // Now really delete.
        deleteRow.tap()
        XCTAssertTrue(alert.waitForExistence(timeout: 5))
        alert.buttons["Delete"].tap()
        XCTAssertTrue(app.textFields["loginEmail"].waitForExistence(timeout: 20))

        // The account is gone, so signing in with it fails.
        fillLogin(email: email)
        app.buttons["loginSignIn"].tap()
        let failed = app.alerts["Could not sign in"]
        XCTAssertTrue(failed.waitForExistence(timeout: 10))
        failed.buttons["OK"].tap()
    }

    func testTwoReadersOnOnePhoneKeepSeparateData() {
        launch(reset: true)

        // Reader A makes the text size Large.
        let emailA = newEmail()
        createAccount(email: emailA)
        openSettings()
        let textSizeA = app.buttons["settingsTextSize"]
        XCTAssertTrue(textSizeA.waitForExistence(timeout: 5))
        XCTAssertTrue(textSizeA.label.contains("Medium"), textSizeA.label)
        textSizeA.tap()
        XCTAssertTrue(textSizeA.label.contains("Large"), textSizeA.label)
        // Give the background save a moment to reach the emulator.
        sleep(2)
        tapSignOut()

        // Reader B starts fresh.
        createAccount(email: newEmail())
        openSettings()
        let textSizeB = app.buttons["settingsTextSize"]
        XCTAssertTrue(textSizeB.waitForExistence(timeout: 5))
        XCTAssertTrue(textSizeB.label.contains("Medium"), textSizeB.label)
        tapSignOut()

        // Reader A comes back and finds the saved setting.
        signIn(email: emailA)
        openSettings()
        let textSizeAgain = app.buttons["settingsTextSize"]
        XCTAssertTrue(textSizeAgain.waitForExistence(timeout: 5))
        XCTAssertTrue(textSizeAgain.label.contains("Large"), textSizeAgain.label)

        // Still signed in after a relaunch, and still Large.
        app.terminate()
        launch(reset: false)
        XCTAssertTrue(app.buttons["todayButton"].waitForExistence(timeout: 15))
        openSettings()
        let textSizeLast = app.buttons["settingsTextSize"]
        XCTAssertTrue(textSizeLast.waitForExistence(timeout: 5))
        XCTAssertTrue(textSizeLast.label.contains("Large"), textSizeLast.label)
    }
}
