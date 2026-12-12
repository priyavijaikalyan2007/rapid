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

    func testAppearanceToggleIsDirectAndPersists() throws
    {
        let app = example()
        let appearance = app.buttons["reader-appearance-toggle"]
        XCTAssertTrue(appearance.waitForExistence(timeout: 5))
        XCTAssertTrue(appearance.isHittable)
        appearance.tap()
        let chosen = appearance.value as? String
        XCTAssertTrue(["Light", "Dark"].contains(chosen ?? ""))
        XCTAssertFalse(app.buttons["Done"].exists)
        app.terminate()
        app.launch()
        expectDocument("Mobile first document", in: app)
        XCTAssertEqual(appearance.value as? String, chosen)
        appearance.tap()
        XCTAssertNotEqual(appearance.value as? String, chosen)
        appearance.press(forDuration: 1)
        let system = app.buttons["System"]
        XCTAssertTrue(system.waitForExistence(timeout: 5))
        system.tap()
        XCTAssertEqual(appearance.value as? String, "System")
        let capture = XCTAttachment(screenshot: app.screenshot())
        capture.name = "Direct appearance toolbar control"
        capture.lifetime = .keepAlways
        add(capture)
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

    func testReaderPassesAccessibilityAudit() throws
    {
        let app = example()
        XCTAssertTrue(app.activityIndicators.firstMatch.waitForNonExistence(timeout: 15))
        XCTExpectFailure("Open investigation #90: anonymous WebKit hit-region finding.")
        try app.performAccessibilityAudit
        { issue in
            let report = XCTAttachment(string: issue.detailedDescription + "\n" +
                (issue.element?.debugDescription ?? "No identified element"))
            report.name = "Accessibility finding"
            report.lifetime = .keepAlways
            self.add(report)
            return false
        }
    }

    func testHardwareKeyboardFindAndOpenCommands() throws
    {
        let app = example()
        app.webViews.staticTexts["Mobile first document"].firstMatch.tap()
        XCTExpectFailure("Open investigation #89: synthesized keys need physical keyboard confirmation.")
        app.typeKey("o", modifierFlags: .command)
        let initialCancel = app.buttons["Cancel"].firstMatch
        XCTAssertTrue(initialCancel.waitForExistence(timeout: 5))
        initialCancel.tap()
        app.typeKey("f", modifierFlags: .command)
        let find = app.textFields["Find in document"]
        XCTAssertTrue(find.waitForExistence(timeout: 5))
        find.typeText("passage")
        app.buttons["Done"].tap()
        app.typeKey("o", modifierFlags: .command)
        let cancel = app.buttons["Cancel"].firstMatch
        XCTAssertTrue(cancel.waitForExistence(timeout: 5))
        cancel.tap()
        expectDocument("Mobile first document", in: app)
    }

    func testReleaseFilePickerCapture() throws
    {
        let device = ProcessInfo.processInfo.environment["SIMULATOR_DEVICE_NAME"] ?? ""
        try XCTSkipUnless(device.hasPrefix("Monoleaf Release133 Screenshot"))
        let app = XCUIApplication()
        app.launch()
        openPublicExample(in: app)
        XCTAssertTrue(app.navigationBars["Welcome.md"].firstMatch.waitForExistence(timeout: 15))
        let indexed = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH '14 blocks'")).firstMatch
        XCTAssertTrue(indexed.waitForExistence(timeout: 15))
        let report = XCTAttachment(string: app.debugDescription)
        report.name = "Public release reader hierarchy"
        report.lifetime = .keepAlways
        add(report)
        let screenshot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        screenshot.name = "Public release reader"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    func testReleaseNotesSurviveNativeFileReopen() throws
    {
        let device = ProcessInfo.processInfo.environment["SIMULATOR_DEVICE_NAME"] ?? ""
        try XCTSkipUnless(device.hasPrefix("Monoleaf Release133 Screenshot"))
        let app = XCUIApplication()
        app.launch()
        openPublicExample(in: app)
        waitForPublicDocument(in: app)
        let editor = publicNotes(in: app)
        replacePublicNote(editor, in: app)
        app.buttons["Done"].tap()
        app.terminate()
        app.launch()
        openPublicExample(in: app)
        waitForPublicDocument(in: app)
        XCTAssertEqual(
            publicNotes(in: app).value as? String,
            "Public example reading note.\nCompare the table, equation, and diagram before exporting."
        )
        let screenshot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        screenshot.name = "Public release notes"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    private func waitForPublicDocument(in app: XCUIApplication)
    {
        XCTAssertTrue(app.navigationBars["Welcome.md"].firstMatch.waitForExistence(timeout: 15))
        let indexed = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH '14 blocks'")).firstMatch
        XCTAssertTrue(indexed.waitForExistence(timeout: 15))
        XCTAssertTrue(app.activityIndicators.firstMatch.waitForNonExistence(timeout: 15))
    }

    private func publicNotes(in app: XCUIApplication) -> XCUIElement
    {
        let notes = app.buttons["Notes"]
        if !notes.exists || !notes.isHittable
        {
            app.buttons["Notes and Annotations"].tap()
        }
        XCTAssertTrue(notes.waitForExistence(timeout: 5))
        notes.tap()
        let editor = app.descendants(matching: .any).matching(identifier: "reading-notes").firstMatch
        XCTAssertTrue(editor.waitForExistence(timeout: 5))
        let editable = expectation(for: NSPredicate(format: "enabled == true"), evaluatedWith: editor)
        wait(for: [editable], timeout: 5)
        return editor
    }

    private func replacePublicNote(_ editor: XCUIElement, in app: XCUIApplication)
    {
        editor.tap()
        let old = editor.value as? String ?? ""
        if !old.isEmpty
        {
            editor.press(forDuration: 1)
            publicEditAction("Select All", in: app).tap()
            publicEditAction("Cut", in: app).tap()
        }
        XCTAssertEqual(editor.value as? String, "")
        editor.typeText("Public example reading note.\nCompare the table, equation, and diagram before exporting.")
        XCTAssertEqual(
            editor.value as? String,
            "Public example reading note.\nCompare the table, equation, and diagram before exporting."
        )
    }

    private func publicEditAction(_ title: String, in app: XCUIApplication) -> XCUIElement
    {
        let menu = app.menuItems[title].firstMatch
        if menu.waitForExistence(timeout: 1)
        {
            return menu
        }
        let button = app.buttons[title].firstMatch
        XCTAssertTrue(button.waitForExistence(timeout: 5))
        return button
    }

    private func openPublicExample(in app: XCUIApplication)
    {
        app.buttons["Open File"].firstMatch.tap()
        XCTAssertTrue(app.buttons["Cancel"].firstMatch.waitForExistence(timeout: 8))
        if app.buttons["Browse"].exists
        {
            app.buttons["Browse"].tap()
        }
        enterPublicFolder(in: app)
        let file = app.cells.matching(NSPredicate(format: "label BEGINSWITH 'Welcome'")).firstMatch
        XCTAssertTrue(file.waitForExistence(timeout: 5))
        file.tap()
        if app.buttons["Open"].exists && app.buttons["Open"].isEnabled
        {
            app.buttons["Open"].tap()
        }
    }

    private func enterPublicFolder(in app: XCUIApplication)
    {
        let place = UIDevice.current.userInterfaceIdiom == .pad ? "On My iPad" : "On My iPhone"
        let local = app.cells["DOC.sidebar.item." + place]
        for _ in 0 ..< 4
        {
            if local.exists
            {
                break
            }
            let back = app.buttons["BackButton"].firstMatch
            if back.exists
            {
                back.tap()
            }
        }
        XCTAssertTrue(local.waitForExistence(timeout: 5))
        local.tap()
        for name in ["Monoleaf", "Review Examples"]
        {
            let folder = app.cells.matching(NSPredicate(format: "label BEGINSWITH %@", name)).firstMatch
            XCTAssertTrue(folder.waitForExistence(timeout: 5))
            folder.tap()
        }
    }
}
