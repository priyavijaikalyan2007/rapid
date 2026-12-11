// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: f3a06ce9-abde-4ac7-b902-3c12a9663248
// COMPONENT: Native reading-library acceptance
// PURPOSE: Verify selected Start, restored file tabs, saved notes and live workspace badges using synthetic files.
import XCTest

@MainActor
final class ReadingLibraryUITests: XCTestCase
{
    override func setUpWithError() throws
    {
        continueAfterFailure = false
        XCUIDevice.shared.orientation = .portrait
    }

    func testWorkspaceBrowserUsesFolderCardsInDarkMode() throws
    {
        let app = application()
        app.launch()
        expect("Mobile first document", in: app)
        let appearance = app.buttons["reader-appearance-toggle"]
        appearance.press(forDuration: 1)
        app.buttons["Dark"].tap()
        showFiles(in: app)
        let browser = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Workspace: '")).firstMatch
        XCTAssertTrue(browser.waitForExistence(timeout: 5))
        browser.tap()
        let search = app.textFields["Search workspaces"]
        XCTAssertTrue(search.waitForExistence(timeout: 5))
        let card = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'workspace-card-'")).firstMatch
        XCTAssertTrue(card.waitForExistence(timeout: 5))
        XCTAssertTrue(card.isHittable)
        attach(app, "Dark workspace folder picker")
        card.tap()
        XCTAssertFalse(search.exists)
        expect("Mobile first document", in: app)
    }

    func testSidebarKeepsAllNavigationLabels() throws
    {
        let app = application()
        app.launch()
        expect("Mobile first document", in: app)
        showFiles(in: app)
        for name in ["Contents", "Links", "History", "Files"]
        {
            let button = app.buttons[name].firstMatch
            XCTAssertTrue(button.waitForExistence(timeout: 5))
            XCTAssertTrue(button.isHittable)
            button.tap()
        }
        attach(app, "Text navigation in the compact sidebar")
    }

    func testWorkspaceCardsAndFileRowsSupportLibraryNavigation() throws
    {
        try XCTSkipUnless(UIDevice.current.userInterfaceIdiom == .pad)
        let app = application()
        app.launch()
        expect("Mobile first document", in: app)
        writeNote("A synthetic library note", in: app)
        showStart(in: app)
        XCTAssertTrue(app.staticTexts["reader-start-page"].waitForExistence(timeout: 8))
        attach(app, "01 Start layout")
        app.buttons["Reading Library"].firstMatch.tap()
        XCTAssertTrue(app.textFields["reading-library-search"].waitForExistence(timeout: 8))
        attach(app, "02 Reading library files")
        app.buttons["Workspaces"].tap()
        attach(app, "03 Reading library workspaces")
        let folder = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'workspace-card-'"))
            .firstMatch
        XCTAssertTrue(folder.waitForExistence(timeout: 8))
        folder.tap()
        expect("Mobile first document", in: app)
    }

    func testRelaunchSelectsStartAndRestoresPreviousFileTabsAndNotes() throws
    {
        let app = application()
        app.launchArguments.append("--restore-tabs-test")
        app.launch()
        expect("Mobile first document", in: app)
        writeNote("First saved note", in: app)
        openSecond(in: app)
        writeNote("Second saved note", in: app)
        showStart(in: app)
        XCTAssertTrue(app.staticTexts["reader-start-page"].waitForExistence(timeout: 8))
        app.terminate()
        app.launch()
        XCTAssertTrue(app.staticTexts["reader-start-page"].waitForExistence(timeout: 10))
        app.buttons["Documents"].tap()
        XCTAssertTrue(documentTab("First.md", in: app).exists)
        XCTAssertTrue(documentTab("Second.md", in: app).exists)
        documentTab("Second.md", in: app).tap()
        expect("Mobile second document", in: app)
        XCTAssertEqual(openNotes(in: app).value as? String, "Second saved note")
        app.buttons["Done"].tap()
        app.buttons["Documents"].tap()
        documentTab("First.md", in: app).tap()
        expect("Mobile first document", in: app)
        XCTAssertEqual(openNotes(in: app).value as? String, "First saved note")
        app.buttons["Done"].tap()
        showStart(in: app)
        XCTAssertTrue(app.staticTexts["reader-start-page"].waitForExistence(timeout: 8))
        attach(app, "Start selected with restored document tabs")
    }

    func testSavedNotesAppearInFilesAndSearchableReadingLibrary() throws
    {
        let app = application()
        app.launch()
        expect("Mobile first document", in: app)
        writeNote("# A saved reading note", in: app)
        showFiles(in: app)
        let row = app.buttons["First.md"]
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        let savedBadge = expectation(for: NSPredicate(format: "value CONTAINS %@", "Saved notes"), evaluatedWith: row)
        wait(for: [savedBadge], timeout: 8)
        if app.buttons["Done"].exists && app.buttons["Done"].isHittable
        {
            app.buttons["Done"].tap()
        }
        showStart(in: app)
        app.buttons["Reading Library"].firstMatch.tap()
        let search = app.textFields["reading-library-search"]
        XCTAssertTrue(search.waitForExistence(timeout: 8))
        let saved = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'reading-file-'")).firstMatch
        XCTAssertTrue(saved.waitForExistence(timeout: 8))
        search.tap()
        search.typeText("NoSuchSyntheticFile")
        XCTAssertTrue(app.staticTexts["No matching saved reading data."].waitForExistence(timeout: 8))
        search.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: "NoSuchSyntheticFile".count) + "\n")
        XCTAssertTrue(saved.waitForExistence(timeout: 8))
        saved.tap()
        expect("Mobile first document", in: app)
        XCTAssertEqual(openNotes(in: app).value as? String, "# A saved reading note")
        attach(app, "Saved notes reopened from reading library")
    }

    func testSidebarTabsAndNotesPaneRestoreAfterRelaunch() throws
    {
        let app = application()
        app.launchArguments.append("--restore-tabs-test")
        app.launch()
        expect("Mobile first document", in: app)
        showFiles(in: app)
        app.buttons["Links"].tap()
        let inlineNavigation = !app.buttons["Done"].exists
        if !inlineNavigation
        {
            app.buttons["Done"].tap()
        }
        _ = openNotes(in: app)
        app.terminate()
        app.launch()
        XCTAssertTrue(app.staticTexts["reader-start-page"].waitForExistence(timeout: 10))
        app.buttons["Documents"].tap()
        documentTab("First.md", in: app).tap()
        let editor = app.descendants(matching: .any).matching(identifier: "reading-notes").firstMatch
        XCTAssertTrue(editor.waitForExistence(timeout: 10))
        if inlineNavigation
        {
            XCTAssertTrue(app.buttons["Links"].isHittable)
        }
        else
        {
            app.buttons["Done"].tap()
            app.buttons["reader-sidebar-toggle"].tap()
        }
        XCTAssertTrue(app.buttons["Links"].isSelected)
        attach(app, "Restored sidebar tabs and Notes pane")
    }

    private func documentTab(_ title: String, in app: XCUIApplication) -> XCUIElement
    {
        app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'document-tab-' AND label == %@", title))
            .firstMatch
    }

    private func application() -> XCUIApplication
    {
        let app = XCUIApplication()
        app.launchArguments = ["--smoke-test", "--mobile-ui-test", "--mobile-test-session", UUID().uuidString]
        return app
    }

    private func showStart(in app: XCUIApplication)
    {
        app.buttons["Documents"].tap()
        app.buttons["Start Page"].tap()
    }

    private func showFiles(in app: XCUIApplication)
    {
        if !app.buttons["Files"].exists || !app.buttons["Files"].isHittable
        {
            app.buttons["reader-sidebar-toggle"].tap()
        }
        app.buttons["Files"].tap()
    }

    private func openSecond(in app: XCUIApplication)
    {
        showFiles(in: app)
        let row = app.buttons["Second.md"]
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        row.press(forDuration: 1)
        app.buttons["Open in New Tab"].tap()
        expect("Mobile second document", in: app)
    }

    private func openNotes(in app: XCUIApplication) -> XCUIElement
    {
        let editor = app.descendants(matching: .any).matching(identifier: "reading-notes").firstMatch
        if editor.exists && editor.isHittable
        {
            return editor
        }
        let notes = app.buttons["Notes"]
        if !notes.exists
        {
            app.buttons["Notes and Annotations"].tap()
        }
        XCTAssertTrue(notes.waitForExistence(timeout: 5))
        notes.tap()
        XCTAssertTrue(editor.waitForExistence(timeout: 5))
        return editor
    }

    private func writeNote(_ text: String, in app: XCUIApplication)
    {
        let editor = openNotes(in: app)
        editor.tap()
        editor.typeText(text)
        app.buttons["Done"].tap()
    }

    private func expect(_ title: String, in app: XCUIApplication)
    {
        XCTAssertTrue(app.webViews.staticTexts[title].firstMatch.waitForExistence(timeout: 15))
    }

    private func attach(_ app: XCUIApplication, _ title: String)
    {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = title
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
