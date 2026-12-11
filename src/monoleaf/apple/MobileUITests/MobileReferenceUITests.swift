// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: e0126301-c586-47bf-8c0f-34e8be697e44
// Created: 2026
// COMPONENT: Mobile single-file reference regressions
// PURPOSE: Exercise actual touch links and reference toggles using isolated app-owned examples.
import XCTest

@MainActor
final class MobileReferenceUITests: XCTestCase
{
    override func setUpWithError() throws
    {
        continueAfterFailure = false
    }

    private func example(paper: Bool = false) -> XCUIApplication
    {
        let app = XCUIApplication()
        app.launchArguments = [
            "--smoke-test",
            "--mobile-ui-test",
            "--single-file-reference-test",
            "--mobile-test-session",
            UUID().uuidString
        ]
        if paper
        {
            app.launchArguments.append("--paper-layout-test")
        }
        app.launch()
        let title = paper ? "Paper layout example" : "Mobile reference example"
        XCTAssertTrue(app.webViews.staticTexts[title].firstMatch.waitForExistence(timeout: 15))
        return app
    }

    func testPagedViewFitsTheWholePaperAndSurvivesRotation() throws
    {
        let app = example(paper: true)
        app.buttons["Document Actions"].tap()
        app.buttons["View and Navigation"].tap()
        app.buttons["Reading Layout"].tap()
        app.buttons["Pages"].tap()
        expectEighthParagraph(in: app)
        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.lifetime = .keepAlways
        add(screenshot)
        XCUIDevice.shared.orientation = .landscapeLeft
        XCUIDevice.shared.orientation = .portrait
        expectEighthParagraph(in: app)
    }

    private func expectEighthParagraph(in app: XCUIApplication)
    {
        let paragraph = app.webViews.staticTexts.matching(
            NSPredicate(format: "label BEGINSWITH 'Paragraph 8.'")
        ).firstMatch
        let visible = expectation(
            for: NSPredicate
            { _, _ in
                paragraph.exists && app.webViews.firstMatch.frame.contains(paragraph.frame)
            },
            evaluatedWith: nil
        )
        wait(for: [visible], timeout: 10)
    }

    func testAuthoredSiblingLinkOpensFromAnAppOwnedSingleFile() throws
    {
        let app = example()
        app.webViews.links["companion guide"].firstMatch.tap()
        XCTAssertTrue(app.webViews.staticTexts["Companion guide"].firstMatch.waitForExistence(timeout: 10))
    }

    func testAppOwnedSingleFileListsItsSiblingDocuments() throws
    {
        let app = example()
        if app.webViews.firstMatch.frame.minX < 100
        {
            app.buttons["reader-sidebar-toggle"].tap()
        }
        XCTAssertTrue(app.buttons["Guide.md"].waitForExistence(timeout: 5))
    }

    func testImplicitFilenameOpensANewTabAfterEnablingReferences() throws
    {
        let app = example()
        enableReferences(in: app)
        let link = app.webViews.links["Guide.md"].firstMatch
        XCTAssertTrue(link.waitForExistence(timeout: 10))
        link.tap()
        XCTAssertTrue(app.webViews.staticTexts["Companion guide"].firstMatch.waitForExistence(timeout: 10))
        app.buttons["Documents"].tap()
        XCTAssertTrue(app.buttons["Welcome.md"].waitForExistence(timeout: 5))
    }

    func testNumberedSectionLinkJumpsAfterEnablingReferences() throws
    {
        let app = example()
        enableReferences(in: app)
        app.buttons["Document Actions"].tap()
        app.buttons["Find in Document"].tap()
        app.textFields["Find in document"].typeText("§2\n")
        app.buttons["Done"].tap()
        let link = app.webViews.links["§2"].firstMatch
        XCTAssertTrue(link.waitForExistence(timeout: 10))
        link.tap()
        let target = app.webViews.staticTexts["2. Tables and code"].firstMatch
        let visible = expectation(
            for: NSPredicate
            { _, _ in
                target.exists && app.webViews.firstMatch.frame.contains(target.frame)
            },
            evaluatedWith: nil
        )
        wait(for: [visible], timeout: 10)
        let back = app.buttons["reader-back"]
        let forward = app.buttons["reader-forward"]
        XCTAssertTrue(back.isEnabled)
        back.tap()
        let returned = expectation(
            for: NSPredicate
            { _, _ in
                link.exists && app.webViews.firstMatch.frame.contains(link.frame)
            },
            evaluatedWith: nil
        )
        wait(for: [returned], timeout: 10)
        XCTAssertTrue(forward.isEnabled)
        forward.tap()
        wait(for: [expectation(
            for: NSPredicate
            { _, _ in
                target.exists && app.webViews.firstMatch.frame.contains(target.frame)
            },
            evaluatedWith: nil
        )], timeout: 10)
    }

    private func enableReferences(in app: XCUIApplication)
    {
        app.buttons["Document Actions"].tap()
        app.buttons["Settings"].tap()
        SettingsNavigation.select("Navigation", in: app)
        for title in ["Resolve Markdown file references", "Link numbered section references"]
        {
            let toggle = app.switches[title]
            for _ in 0 ..< 10
            {
                if toggle.exists && toggle.isHittable
                {
                    break
                }
                app.swipeUp()
            }
            XCTAssertTrue(toggle.isHittable)
            if toggle.value as? String == "0"
            {
                toggle.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.5)).tap()
            }
            let enabled = expectation(for: NSPredicate(format: "value == '1'"), evaluatedWith: toggle)
            wait(for: [enabled], timeout: 3)
        }
        app.buttons["Done"].tap()
    }
}
