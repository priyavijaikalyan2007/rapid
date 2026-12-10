// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 5481ea8c-d3ab-4827-b721-8b3ab49d638e
// COMPONENT: Native annotation action acceptance
// PURPOSE: Verify visible controls, resizing, durable deletion and undo through real native input.
import XCTest

@MainActor
final class AnnotationActionsUITests: XCTestCase
{
    override func setUpWithError() throws
    {
        continueAfterFailure = false
    }

    func testStructuredCommentResizesCollapsesAndSupportsConfirmedClearWithUndo() throws
    {
        let app = XCUIApplication()
        app.launchArguments = ["--smoke-test", "--mobile-ui-test", "--mobile-test-session", UUID().uuidString]
        app.launch()
        let passage = app.webViews.staticTexts["Select this passage for a reading note."].firstMatch
        XCTAssertTrue(passage.waitForExistence(timeout: 15))
        passage.press(forDuration: 1)
        let comment = app.webViews.buttons["Comment"].firstMatch
        XCTAssertTrue(comment.waitForExistence(timeout: 8))
        comment.tap()
        let editor = app.textViews.matching(NSPredicate(format: "identifier BEGINSWITH 'annotation-comment-'"))
            .firstMatch
        XCTAssertTrue(editor.waitForExistence(timeout: 8))
        editor.tap()
        editor.typeText("First paragraph\nSecond paragraph")
        XCTAssertTrue((editor.value as? String ?? "").contains("First paragraph\nSecond paragraph"))
        XCTAssertTrue(app.buttons["Annotation 1"].exists)
        app.buttons["Done"].tap()
        app.buttons["Notes and Annotations"].tap()
        let collapse = app.buttons["collapse-all-annotations"]
        collapse.tap()
        XCTAssertFalse(editor.exists)
        app.buttons["expand-all-annotations"].tap()
        XCTAssertTrue(editor.waitForExistence(timeout: 5))
        let resize = app.descendants(matching: .any)
            .matching(NSPredicate(format: "identifier BEGINSWITH 'resize-comment-'")).firstMatch
        for _ in 0 ..< 3 where !resize.isHittable
        {
            app.scrollViews["annotation-list"].swipeUp()
        }
        XCTAssertTrue(resize.isHittable)
        let before = editor.frame.height
        let start = resize.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        start.press(forDuration: 0.2, thenDragTo: start.withOffset(CGVector(dx: 0, dy: 65)))
        XCTAssertGreaterThan(editor.frame.height, before + 20)
        for _ in 0 ..< 3 where !collapse.isHittable
        {
            app.scrollViews["annotation-list"].swipeDown()
        }
        app.buttons["clear-annotations"].tap()
        XCTAssertTrue(app.buttons["Cancel"].waitForExistence(timeout: 5))
        app.buttons["Cancel"].tap()
        XCTAssertTrue(app.buttons["Annotation 1"].exists)
        app.buttons["clear-annotations"].tap()
        app.buttons["confirm-clear-annotations"].firstMatch.tap()
        let undo = app.buttons["undo-clear-annotations"]
        XCTAssertTrue(undo.waitForExistence(timeout: 8))
        XCTAssertFalse(app.buttons["Annotation 1"].exists)
        undo.tap()
        XCTAssertTrue(app.buttons["Annotation 1"].waitForExistence(timeout: 8))
        XCTAssertTrue((editor.value as? String ?? "").contains("First paragraph\nSecond paragraph"))
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "Structured annotation restored after confirmed clear"
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
