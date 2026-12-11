// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: bc21c5f2-a17d-43ba-80b5-de955f8dc152
// COMPONENT: Native mobile font selection acceptance
// PURPOSE: Verify grouped operating-system font menus and family selection on phone and tablet.
import XCTest

@MainActor
final class MobileFontUITests: XCTestCase
{
    func testFontGroupsAndSelection() throws
    {
        let app = settingsApplication()
        SettingsNavigation.select("Fonts", in: app)
        let bodyFont = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Body font,")).firstMatch
        for _ in 0 ..< 6 where !bodyFont.exists || !bodyFont.isHittable
        {
            app.swipeUp()
        }
        XCTAssertTrue(bodyFont.exists)
        bodyFont.tap()
        XCTAssertTrue(app.staticTexts["Monospaced fonts"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Other fonts"].firstMatch.exists)
        let menlo = app.buttons["Menlo"]
        XCTAssertTrue(menlo.waitForExistence(timeout: 5))
        menlo.tap()
        XCTAssertTrue(bodyFont.label.contains("Menlo") || (bodyFont.value as? String) == "Menlo")
        for title in ["Annotation font,", "Notes font,"]
        {
            let field = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", title)).firstMatch
            for _ in 0 ..< 8 where !field.exists || !field.isHittable || field.frame.maxY > app.frame.maxY - 130
            {
                app.swipeUp()
            }
            XCTAssertTrue(field.isHittable)
            field.tap()
            XCTAssertTrue(menlo.waitForExistence(timeout: 5))
            menlo.tap()
        }
        app.terminate()
        app.launch()
        XCTAssertTrue(app.buttons["Document Actions"].waitForExistence(timeout: 15))
        app.buttons["Document Actions"].tap()
        app.buttons["Settings"].tap()
        SettingsNavigation.select("Fonts", in: app)
        for title in ["Body font,", "Annotation font,", "Notes font,"]
        {
            let field = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", title)).firstMatch
            for _ in 0 ..< 8 where !field.exists || !field.isHittable || field.frame.maxY > app.frame.maxY - 130
            {
                app.swipeUp()
            }
            XCTAssertTrue(field.label.contains("Menlo") || (field.value as? String) == "Menlo")
        }
        attachSelection(in: app)
    }

    private func settingsApplication() -> XCUIApplication
    {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--smoke-test", "--mobile-ui-test", "--mobile-test-session", UUID().uuidString]
        app.launch()
        XCTAssertTrue(app.buttons["Document Actions"].waitForExistence(timeout: 15))
        app.buttons["Document Actions"].tap()
        app.buttons["Settings"].tap()
        return app
    }

    private func attachSelection(in app: XCUIApplication)
    {
        let capture = XCTAttachment(screenshot: app.screenshot())
        capture.name = "Selected native monospaced font"
        capture.lifetime = .keepAlways
        add(capture)
    }
}
