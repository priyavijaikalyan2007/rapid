// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 40ee0cf8-5a0b-4c9f-bc0b-3b0c8ca1c9d6
// COMPONENT: Adaptive native Settings acceptance
// PURPOSE: Reach focused categories and preserve automatic settings saves across real app launches.
import XCTest

@MainActor
final class MobileSettingsUITests: XCTestCase
{
    func testCategoriesNavigateAndReaderSettingsPersist() throws
    {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--smoke-test", "--mobile-ui-test", "--mobile-test-session", UUID().uuidString]
        app.launch()
        openSettings(in: app)
        select("Reading layout", in: app)
        let gutter = app.switches["Show source line numbers"]
        XCTAssertTrue(gutter.waitForExistence(timeout: 5))
        gutter.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.5)).tap()
        XCTAssertEqual(gutter.value as? String, "1")
        app.buttons["Done"].tap()
        app.terminate()
        app.launch()
        openSettings(in: app)
        select("Reading layout", in: app)
        XCTAssertEqual(gutter.value as? String, "1")
        select("Fonts", in: app)
        XCTAssertTrue(app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Body font,'"))
            .firstMatch.waitForExistence(timeout: 5))
        select("Remote content", in: app)
        XCTAssertTrue(app.switches["remote-content-enabled"].waitForExistence(timeout: 5))
        select("About", in: app)
        XCTAssertTrue(app.staticTexts["Monoleaf"].firstMatch.waitForExistence(timeout: 5))
        let capture = XCTAttachment(screenshot: app.screenshot())
        capture.name = "Native Settings categories"
        capture.lifetime = .keepAlways
        add(capture)
        XCTAssertTrue(app.buttons["Done"].isHittable)
        app.buttons["Done"].tap()
    }

    func testHelpAndAboutShowInlineContent() throws
    {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--smoke-test", "--mobile-ui-test", "--mobile-test-session", UUID().uuidString]
        app.launch()
        openSettings(in: app)
        select("Help", in: app)
        XCTAssertTrue(app.staticTexts["Open files and folders"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Monoleaf Help"].exists)
        XCTAssertEqual(app.buttons.matching(identifier: "Done").count, 1)
        select("About", in: app)
        XCTAssertTrue(app.staticTexts["Monoleaf"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Version '"))
            .firstMatch.exists)
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'Outcrop Inc'"))
            .firstMatch.exists)
        XCTAssertFalse(app.buttons["About Monoleaf"].exists)
        XCTAssertEqual(app.buttons.matching(identifier: "Done").count, 1)
        let capture = XCTAttachment(screenshot: app.screenshot())
        capture.name = "Inline About category"
        capture.lifetime = .keepAlways
        add(capture)
        app.buttons["Done"].tap()
    }

    func testTableAppearanceControlsPersist() throws
    {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--smoke-test", "--mobile-ui-test", "--mobile-test-session", UUID().uuidString]
        app.launch()
        openSettings(in: app)
        select("Tables", in: app)
        let footer = app.switches["Style the final row as a footer"]
        XCTAssertTrue(footer.waitForExistence(timeout: 5))
        footer.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.5)).tap()
        app.buttons["Done"].tap()
        app.terminate()
        app.launch()
        openSettings(in: app)
        select("Tables", in: app)
        XCTAssertEqual(footer.value as? String, "1")
        XCTAssertTrue(app.switches["Interior borders"].exists)
        XCTAssertTrue(app.switches["Exterior border"].exists)
        select("Text size", in: app)
        checkCharacterSpacing(in: app)
        app.buttons["Done"].tap()
    }

    private func checkCharacterSpacing(in app: XCUIApplication)
    {
        let spacing = app.steppers.matching(NSPredicate(format: "label BEGINSWITH 'Character spacing:'"))
            .firstMatch
        let increment = app.buttons["character-spacing-Increment"]
        for _ in 0 ..< 6
        {
            if increment.exists, increment.frame.minY > 100, increment.frame.maxY < app.frame.maxY - 100
            {
                break
            }
            app.swipeUp()
        }
        XCTAssertTrue(increment.exists)
        increment.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        let changed = expectation(
            for: NSPredicate
            { _, _ in
                abs((Double(spacing.value as? String ?? "") ?? -1) - 0.01) < 0.0001
            },
            evaluatedWith: nil
        )
        wait(for: [changed], timeout: 5)
    }

    private func openSettings(in app: XCUIApplication)
    {
        XCTAssertTrue(app.buttons["Document Actions"].waitForExistence(timeout: 15))
        app.buttons["Document Actions"].tap()
        app.buttons["Settings"].tap()
    }

    private func select(_ title: String, in app: XCUIApplication)
    {
        SettingsNavigation.select(title, in: app)
    }
}
