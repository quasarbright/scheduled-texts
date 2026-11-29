import XCTest

/// iPhone Duo, unfolded: Settings > Birthdays open in the side panel, then
/// rotated to portrait (Settings becomes a sheet) and back. The Birthdays
/// page should stay open each time; it dropped back to Settings' first page
/// (2026-11-29).
///
/// Run on the Duo simulator, unfolded. Skipped on other devices, where
/// landscape never shows the side panel.
final class DuoSettingsRotationTests: XCTestCase {
    override func tearDown() {
        XCUIDevice.shared.orientation = .portrait
        super.tearDown()
    }

    func testBirthdaysStaysOpenThroughRotation() throws {
        XCUIDevice.shared.orientation = .landscapeLeft
        let app = XCUIApplication()
        app.launch()
        dismissAlerts()
        sleep(1)

        app.buttons["Settings"].firstMatch.tap()
        let birthdaysLink = app.buttons["settings.birthdays"].firstMatch
        XCTAssertTrue(birthdaysLink.waitForExistence(timeout: 5))
        // The phone and folded layouts show Settings as a sheet with Done.
        if app.navigationBars["Settings"].buttons["Done"].exists {
            throw XCTSkip("No side panel here: needs the iPhone Duo unfolded")
        }
        birthdaysLink.tap()

        let birthdaySwitch = app.switches["Birthday Texts"].firstMatch
        XCTAssertTrue(birthdaySwitch.waitForExistence(timeout: 5), "Birthdays didn't open")

        XCUIDevice.shared.orientation = .portrait
        sleep(2)
        // XCUIDevice's orientation doesn't rotate the Duo simulator's inner
        // screen (the window stays 951x669 for every orientation), so
        // without this the test passed on the broken code too. The red and
        // green for this bug were checked by hand with the Simulator's
        // rotate (2026-11-29); on a device where rotation takes, this runs.
        let window = app.windows.firstMatch.frame
        if window.width > window.height {
            throw XCTSkip("XCUIDevice can't rotate this screen; check Settings > Birthdays through rotation by hand")
        }
        XCTAssertTrue(birthdaySwitch.waitForExistence(timeout: 5), "Rotating to portrait left Birthdays")

        XCUIDevice.shared.orientation = .landscapeLeft
        sleep(2)
        XCTAssertTrue(birthdaySwitch.waitForExistence(timeout: 5), "Rotating back to landscape left Birthdays")
        XCTAssertEqual(app.state, .runningForeground, "The app crashed")
    }

    private func dismissAlerts() {
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        for name in ["Allow", "Allow Full Access", "OK", "Continue"] {
            let b = springboard.alerts.buttons[name].firstMatch
            if b.waitForExistence(timeout: 1) { b.tap() }
        }
    }
}
