// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: beed1447-5b99-407a-a453-96e5aed02f19
// COMPONENT: Monoleaf native acceptance tests
// PURPOSE: Verify core native reading and keyboard journeys in the actual application.
import XCTest

@MainActor
final class ReaderUITests: XCTestCase
{
    func testNarrowSidebarKeepsEveryNavigationSectionAvailable() throws
    {
        let app = XCUIApplication()
        app.launchArguments = ["--demo"]
        app.launch()
        let window = app.windows.firstMatch
        XCTAssertTrue(window.waitForExistence(timeout: 15))
        let corner = window.coordinate(withNormalizedOffset: CGVector(dx: 1, dy: 1))
            .withOffset(CGVector(dx: -2, dy: -2))
        let narrow = window.coordinate(withNormalizedOffset: .zero).withOffset(CGVector(dx: 660, dy: 500))
        corner.press(forDuration: 0.1, thenDragTo: narrow)
        for name in ["Files", "Contents", "Links", "History"]
        {
            let section = app.buttons[name]
            XCTAssertTrue(section.waitForExistence(timeout: 15))
            XCTAssertTrue(section.isHittable)
        }
    }

    func testAnnotationCommentsAcceptReturnAsANewParagraph() throws
    {
        let app = XCUIApplication()
        app.launchArguments = ["--demo"]
        app.launch()
        let document = app.webViews.firstMatch
        XCTAssertTrue(document.waitForExistence(timeout: 15))
        document.click()
        app.typeKey("a", modifierFlags: .command)
        app.buttons["Notes and Annotations"].click()
        let highlight = app.buttons["Highlight"]
        XCTAssertTrue(highlight.waitForExistence(timeout: 8))
        let enabled = expectation(for: NSPredicate(format: "enabled == true"), evaluatedWith: highlight)
        wait(for: [enabled], timeout: 5)
        highlight.click()
        let editor = app.textViews.matching(NSPredicate(format: "identifier BEGINSWITH 'annotation-comment-'"))
            .firstMatch
        XCTAssertTrue(editor.waitForExistence(timeout: 8))
        editor.click()
        editor.typeText("First paragraph\nSecond paragraph")
        XCTAssertTrue((editor.value as? String ?? "").contains("First paragraph\nSecond paragraph"))
    }

    func testExportOptionsShowContentPlacementAndDestination() throws
    {
        let app = XCUIApplication()
        app.launchArguments = ["--demo"]
        app.launch()
        XCTAssertTrue(app.buttons["Contents"].waitForExistence(timeout: 15))
        app.menuBars.menuBarItems["File"].click()
        app.menuItems["Export Reading Data…"].click()
        XCTAssertTrue(app.descendants(matching: .any)["Annotations"].firstMatch.waitForExistence(timeout: 5))
        XCTAssertTrue(app.descendants(matching: .any)["Notes"].firstMatch.exists)
        XCTAssertTrue(app.popUpButtons["Destination"].exists)
    }

    func testDocumentLocationRemainsOpenForCopy() throws
    {
        let app = XCUIApplication()
        app.launchArguments = ["--demo"]
        app.launch()
        let location = app.buttons["Document Location"]
        XCTAssertTrue(location.waitForExistence(timeout: 15))
        location.click()
        let copy = app.buttons["Copy Path"]
        XCTAssertTrue(copy.waitForExistence(timeout: 5))
        copy.hover()
        XCTAssertTrue(copy.exists)
        copy.click()
        XCTAssertTrue(app.staticTexts["Copied"].waitForExistence(timeout: 5))
    }

    func testReadingSidebarAndSettings() throws
    {
        let app = XCUIApplication()
        app.launchArguments = ["--demo"]
        app.launch()
        XCTAssertTrue(app.buttons["Contents"].waitForExistence(timeout: 15))
        app.buttons["Contents"].click()
        XCTAssertTrue(app.staticTexts["Monoleaf"].firstMatch.waitForExistence(timeout: 15))
        app.typeKey(",", modifierFlags: .command)
        XCTAssertTrue(app.staticTexts["Typography"].waitForExistence(timeout: 5))
    }

    func testEscapeDoesNotCloseOrdinaryWindow() throws
    {
        let app = XCUIApplication()
        app.launchArguments = ["--demo"]
        app.launch()
        XCTAssertTrue(app.windows.firstMatch.waitForExistence(timeout: 10))
        app.typeKey(.escape, modifierFlags: [])
        XCTAssertTrue(app.windows.firstMatch.exists)
    }
}
