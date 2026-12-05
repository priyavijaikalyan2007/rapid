// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: ea189ffe-a2be-47c7-9de7-01ab7948a37a
// Created: 2026
// COMPONENT: Adaptive mobile reading toolbar acceptance
// PURPOSE: Verify frequent actions without opening the general document menu.
import XCTest

@MainActor
final class MobileToolbarUITests: XCTestCase
{
    override func setUpWithError() throws
    {
        continueAfterFailure = false
    }

    private func example() -> XCUIApplication
    {
        let app = XCUIApplication()
        app.launchArguments = ["--smoke-test", "--mobile-ui-test", "--mobile-test-session", UUID().uuidString]
        app.launch()
        expectDocument("Mobile first document", in: app)
        return app
    }

    private func expectDocument(_ title: String, in app: XCUIApplication)
    {
        XCTAssertTrue(app.webViews.staticTexts[title].firstMatch.waitForExistence(timeout: 15))
    }

    func testHistoryNavigationIsDirectAndShowsAvailability() throws
    {
        let app = example()
        let back = app.buttons["reader-back"]
        let forward = app.buttons["reader-forward"]
        XCTAssertTrue(back.waitForExistence(timeout: 5))
        XCTAssertTrue(back.isHittable)
        XCTAssertFalse(back.isEnabled)
        XCTAssertFalse(forward.isEnabled)
        app.webViews.links["Second"].firstMatch.tap()
        expectDocument("Mobile second document", in: app)
        XCTAssertTrue(back.isEnabled)
        back.tap()
        expectDocument("Mobile first document", in: app)
        XCTAssertTrue(forward.isEnabled)
        forward.tap()
        expectDocument("Mobile second document", in: app)
    }

    func testSidebarsAreDirectlyReachable() throws
    {
        let app = example()
        let sidebar = app.buttons["reader-sidebar-toggle"]
        let first = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'First.md'")).firstMatch
        XCTAssertTrue(sidebar.waitForExistence(timeout: 5))
        XCTAssertTrue(sidebar.isHittable)
        if first.exists && first.isHittable
        {
            sidebar.tap()
            let hidden = expectation(
                for: NSPredicate
                { _, _ in
                    !first.exists || !first.isHittable
                },
                evaluatedWith: nil
            )
            wait(for: [hidden], timeout: 5)
        }
        sidebar.tap()
        XCTAssertTrue(first.waitForExistence(timeout: 5))
        if app.buttons["Done"].exists
        {
            app.buttons["Done"].tap()
        }
        else
        {
            sidebar.tap()
        }
        app.buttons["Notes and Annotations"].tap()
        XCTAssertTrue(app.buttons["Notes"].waitForExistence(timeout: 5))
    }

    func testLayoutAndZoomPresetsAreDirectlyReachable() throws
    {
        let app = example()
        let layout = app.buttons["reader-layout-toggle"]
        XCTAssertTrue(layout.waitForExistence(timeout: 5))
        XCTAssertTrue(layout.isHittable)
        layout.tap()
        let paged = expectation(for: NSPredicate(format: "value == 'Pages'"), evaluatedWith: layout)
        wait(for: [paged], timeout: 5)
        let zoom = app.buttons["reader-zoom-level"]
        XCTAssertTrue(zoom.isHittable)
        zoom.tap()
        app.buttons["150%"].tap()
        let enlarged = expectation(for: NSPredicate(format: "value == '150%'"), evaluatedWith: zoom)
        wait(for: [enlarged], timeout: 5)
        app.terminate()
        app.launch()
        expectDocument("Mobile first document", in: app)
        XCTAssertEqual(zoom.value as? String, "150%")
        zoom.tap()
        app.buttons["Fit Page Width"].tap()
        let fitted = expectation(for: NSPredicate(format: "value == '100%'"), evaluatedWith: zoom)
        wait(for: [fitted], timeout: 5)
        layout.tap()
        XCTAssertEqual(layout.value as? String, "Pageless")
    }

    func testTabletZoomStepsStayVisibleInPortrait() throws
    {
        try XCTSkipUnless(UIDevice.current.userInterfaceIdiom == .pad)
        let app = example()
        for id in ["reader-zoom-out", "reader-zoom-in", "reader-zoom-level", "reader-layout-toggle"]
        {
            let control = app.buttons[id]
            XCTAssertTrue(control.waitForExistence(timeout: 5))
            XCTAssertTrue(control.isHittable)
            XCTAssertTrue(app.frame.contains(control.frame))
        }
        app.buttons["reader-zoom-in"].tap()
        let zoom = app.buttons["reader-zoom-level"]
        let enlarged = expectation(for: NSPredicate(format: "value == '125%'"), evaluatedWith: zoom)
        wait(for: [enlarged], timeout: 5)
        app.buttons["reader-zoom-out"].tap()
        XCTAssertEqual(zoom.value as? String, "100%")
        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    func testPhoneControlsFitLandscape() throws
    {
        try XCTSkipUnless(UIDevice.current.userInterfaceIdiom == .phone)
        let app = example()
        let portrait = XCTAttachment(screenshot: app.screenshot())
        portrait.name = "Phone portrait reading toolbar"
        portrait.lifetime = .keepAlways
        add(portrait)
        XCUIDevice.shared.orientation = .landscapeLeft
        defer { XCUIDevice.shared.orientation = .portrait }
        let rotated = expectation(
            for: NSPredicate
            { _, _ in
                let frame = app.webViews.firstMatch.frame
                return frame.width > frame.height
            },
            evaluatedWith: nil
        )
        wait(for: [rotated], timeout: 5)
        for id in [
            "reader-back",
            "reader-forward",
            "reader-sidebar-toggle",
            "reader-layout-toggle",
            "reader-zoom-level"
        ]
        {
            let control = app.buttons[id]
            XCTAssertTrue(control.waitForExistence(timeout: 5))
            XCTAssertTrue(control.isHittable)
            XCTAssertTrue(app.frame.contains(control.frame))
        }
        let screenshot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }
}
