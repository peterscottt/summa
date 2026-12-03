import XCTest

/// Automated accessibility audits (Apple's `performAccessibilityAudit`) on every main screen.
///
/// Enforced, the test fails on them: sufficient element description, element detection, trait.
/// (`.action` and `.parentChild` exist in the SDK but are macOS only, so they are not used.)
/// Recorded but not failed: contrast, dynamic type, clipped text, hit region. Each one is
/// printed as a line starting `AUDIT-NOTE:`.
///
/// This is not a person listening with VoiceOver on a phone.
@MainActor
final class AccessibilityAuditTests: XCTestCase {
    private var app: XCUIApplication!
    private var notes = Set<String>()

    private let enforced: XCUIAccessibilityAuditType = [.sufficientElementDescription, .elementDetection, .trait]
    private let recorded: XCUIAccessibilityAuditType = [.contrast, .dynamicType, .textClipped, .hitRegion]

    override func setUp() async throws {
        continueAfterFailure = true
        notes = []
        app = XCUIApplication()
    }

    override func tearDown() async throws {
        for note in notes.sorted() { print(note) }
    }

    // MARK: Helpers

    private var primary: XCUIElement { app.buttons["primaryButton"] }

    private func launch(skipSignup: Bool = true, clockSpeed: Int = 1) {
        var arguments = ["-resetStore", "YES", "-clockSpeed", "\(clockSpeed)"]
        if skipSignup { arguments += ["-skipSignup", "YES"] }
        app.launchArguments = arguments + ["-localStore", "YES"]
        app.launch()
    }

    private func launchToToday(clockSpeed: Int = 1) {
        launch(clockSpeed: clockSpeed)
        XCTAssertTrue(app.staticTexts["todayLabel"].waitForExistence(timeout: 10))
    }

    private func typeName(for type: XCUIAccessibilityAuditType) -> String {
        switch type {
        case .contrast: "contrast"
        case .dynamicType: "dynamicType"
        case .textClipped: "textClipped"
        case .hitRegion: "hitRegion"
        case .sufficientElementDescription: "sufficientElementDescription"
        case .elementDetection: "elementDetection"
        case .trait: "trait"
        default: "other(\(type.rawValue))"
        }
    }

    /// Runs the audit on the current screen.
    private func audit(_ screen: String, file: StaticString = #filePath, line: UInt = #line) {
        usleep(700_000)
        do {
            try app.performAccessibilityAudit(for: enforced.union(recorded)) { [self] issue in
                if recorded.contains(issue.auditType) {
                    let element = issue.element
                    let described = [element?.identifier, element?.label]
                        .compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " / ")
                    notes.insert("AUDIT-NOTE: \(screen) | \(typeName(for: issue.auditType)) | \(described.isEmpty ? issue.compactDescription : described)")
                    return true
                }
                if ignoredElement(screen: screen, issue: issue) != nil { return true }
                let element = issue.element
                print("AUDIT-FAIL: \(screen) | \(typeName(for: issue.auditType)) | id=\(element?.identifier ?? "") label=\(element?.label ?? "") type=\(element?.elementType.rawValue ?? 0) frame=\(element?.frame.debugDescription ?? "") | \(issue.compactDescription)")
                return false
            }
        } catch {
            XCTFail("\(screen): \(error)", file: file, line: line)
        }
    }

    /// Enforced issues deliberately ignored, each with its reason.
    ///
    /// The tile border strips, the full-screen tile pattern behind Today and the thin progress
    /// bar on the Map wall are purely decorative drawings. They already carry
    /// `accessibilityHidden(true)` (and extra variants of it were tried: hiding at the call
    /// site, `accessibilityElement(children: .ignore)`, hiding the inner shapes), yet the audit
    /// still lists them as unlabeled "Other" elements and `sufficientElementDescription`
    /// fails on them. VoiceOver skips them. They are matched by being label-less,
    /// identifier-less "Other" elements that are either a full-width strip, the whole screen,
    /// or the 12 point bar.
    private func ignoredElement(screen: String, issue: XCUIAccessibilityAuditIssue) -> String? {
        guard issue.auditType == .sufficientElementDescription, let element = issue.element,
              element.elementType == .other, element.label.isEmpty, element.identifier.isEmpty
        else { return nil }
        let window = app.windows.firstMatch.frame
        let frame = element.frame
        if frame.width == window.width, frame.height == 22 || frame.height == 44 { return "tile strip" }
        if frame == window { return "tile pattern behind Today" }
        if frame.height == 12 { return "progress bar" }
        return nil
    }

    private func typeIntention(_ text: String) {
        let field = app.textFields["intentionField"]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        for _ in 0..<3 {
            field.tap()
            if app.keyboards.firstMatch.waitForExistence(timeout: 3) { break }
        }
        app.typeText(text)
    }

    private func stepLabel() -> String {
        let step = app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH 'Step '")).firstMatch
        return step.exists ? step.label : ""
    }

    // MARK: Tests

    func testSignupScreens() {
        launch(skipSignup: false)
        let nameField = app.textFields["nameField"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 10))
        audit("Signup name")
        XCTAssertFalse(app.buttons["nameContinue"].isEnabled)
        nameField.tap()
        nameField.typeText("Thomas")
        app.buttons["nameContinue"].tap()
        XCTAssertTrue(app.buttons["welcomeBegin"].waitForExistence(timeout: 10))
        audit("Signup welcome")
        app.buttons["welcomeBegin"].tap()
        XCTAssertTrue(app.buttons["paceDone"].waitForExistence(timeout: 5))
        audit("Signup pace")
    }

    func testTodaySetupAndSession() {
        launchToToday(clockSpeed: 200)
        audit("Today")

        app.buttons["todayButton"].tap()
        XCTAssertTrue(primary.waitForExistence(timeout: 5))
        let bar = app.otherElements["minutesBar"]
        XCTAssertTrue(bar.waitForExistence(timeout: 5))
        bar.coordinate(withNormalizedOffset: CGVector(dx: 5.0 / 60, dy: 0.25)).tap()
        audit("Setup minutes and intention")
        typeIntention("patience")
        primary.tap()

        // Term card, then the reading pages, quiz, feedback and done screen.
        XCTAssertTrue(primary.waitForExistence(timeout: 5))
        audit("Term card")
        var seen = Set<String>()
        for _ in 0..<120 {
            if !primary.waitForExistence(timeout: 1) {
                app.swipeUp()
                continue
            }
            let step = stepLabel()
            for part in ["Objections", "Answer", "Replies"] where step.contains(part) && !seen.contains(part) {
                seen.insert(part)
                audit("Reading \(part.lowercased()) page")
            }
            switch primary.label {
            case "Continue":
                audit("Done")
                return
            case "Next article":
                audit("Hand-off")
                return
            case "Check":
                app.buttons["option-0"].tap()
                if !seen.contains("quiz") {
                    seen.insert("quiz")
                    audit("Quiz with an option selected")
                }
                primary.tap()
                XCTAssertTrue(app.staticTexts["verdict"].waitForExistence(timeout: 5))
                if !seen.contains("feedback") {
                    seen.insert("feedback")
                    audit("Quiz feedback")
                }
            default:
                if primary.isEnabled { primary.tap() } else { app.swipeUp() }
            }
            usleep(350_000)
        }
        XCTFail("Article did not finish")
    }

    func testBookScreens() {
        launchToToday()
        app.buttons["tab-book"].tap()
        XCTAssertTrue(app.staticTexts["Summa Theologiae"].waitForExistence(timeout: 5))
        audit("Book contents")
        app.buttons["question-I-II.1"].tap()
        XCTAssertTrue(app.buttons["article-I-II.1.1"].waitForExistence(timeout: 5))
        audit("Book question")
        app.buttons["article-I-II.1.1"].tap()
        XCTAssertTrue(app.buttons["textSize"].waitForExistence(timeout: 5))
        audit("Book article")
    }

    func testMapTreatiseAndSettings() {
        launchToToday()
        app.buttons["tab-map"].tap()
        XCTAssertTrue(app.buttons["todayBack"].waitForExistence(timeout: 5) || app.buttons["openTreatise"].exists)
        if app.buttons["todayBack"].exists {
            app.buttons["todayBack"].tap()
        } else {
            app.buttons["openTreatise"].tap()
        }
        XCTAssertTrue(app.buttons["treatiseQuestion-I-II.1"].waitForExistence(timeout: 5))
        audit("Treatise")
        app.buttons["backLink"].tap()
        XCTAssertTrue(app.staticTexts["mapProgress"].waitForExistence(timeout: 5))
        audit("Map wall")
        app.buttons["settingsButton"].tap()
        XCTAssertTrue(app.buttons["settingsTextSize"].waitForExistence(timeout: 5))
        audit("Settings")
    }

    func testMasteryScreens() {
        launchToToday()
        app.buttons["tab-mastery"].tap()
        XCTAssertTrue(app.staticTexts["masterySummary"].waitForExistence(timeout: 5))
        audit("Mastery tree")
        app.buttons["concept-will"].tap()
        app.buttons["conceptCard"].tap()
        XCTAssertTrue(app.staticTexts["conceptSummary"].waitForExistence(timeout: 5))
        audit("Concept page")
    }
}
