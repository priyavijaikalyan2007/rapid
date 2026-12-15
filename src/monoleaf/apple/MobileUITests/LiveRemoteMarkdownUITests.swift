// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: a41f4e54-2068-4af5-adbd-9f8a210f188e
// COMPONENT: Opt-in live remote reading acceptance
// PURPOSE: Verify an explicitly selected public GitHub source through the real URL form and download path.
import Foundation
import XCTest

@MainActor
final class LiveRemoteMarkdownUITests: XCTestCase
{
    func testPublicGitHubMarkdownOpensInANewTab() throws
    {
        guard let input = ProcessInfo.processInfo.environment["MONOLEAF_LIVE_MARKDOWN_URL"],
              URL(string: input)?.scheme == "https"
        else
        {
            throw XCTSkip("Set TEST_RUNNER_MONOLEAF_LIVE_MARKDOWN_URL to enable this live network check.")
        }
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--smoke-test", "--mobile-ui-test", "--mobile-test-session", UUID().uuidString]
        app.launch()
        XCTAssertTrue(app.webViews.staticTexts["Mobile first document"].firstMatch.waitForExistence(timeout: 15))
        app.buttons["Document Actions"].tap()
        app.buttons["Open Markdown URL"].tap()
        let field = app.textFields["markdown-url-input"]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        field.typeText(input)
        app.buttons["Open"].tap()
        XCTAssertTrue(app.webViews.staticTexts["GitHub Markup"].firstMatch.waitForExistence(timeout: 40))
        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Public GitHub Markdown import"
        screenshot.lifetime = .keepAlways
        add(screenshot)
        app.buttons["Documents"].tap()
        XCTAssertTrue(app.buttons["First.md"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["README.md"].exists)
    }

    func testSafariSharesGitHubFileWithoutShortcut() throws
    {
        guard ProcessInfo.processInfo.environment["MONOLEAF_LIVE_SHARE"] == "1"
        else
        {
            throw XCTSkip("Enable MONOLEAF_LIVE_SHARE on an English simulator configured for Safari.")
        }
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--smoke-test", "--mobile-ui-test", "--mobile-test-session", UUID().uuidString]
        app.launch()
        XCTAssertTrue(app.webViews.staticTexts["Mobile first document"].firstMatch.waitForExistence(timeout: 15))
        let safari = XCUIApplication(bundleIdentifier: "com.apple.mobilesafari")
        safari.open(try XCTUnwrap(URL(string: "https://github.com/github/markup/blob/master/README.md")))
        let share = safari.descendants(matching: .any).matching(
            NSPredicate(format: "label IN %@", ["Share", "Share…", "Share..."])
        ).firstMatch
        if !share.waitForExistence(timeout: 4)
        {
            safari.buttons["MoreMenuButton"].tap()
            XCTAssertTrue(share.waitForExistence(timeout: 5))
        }
        share.tap()
        try selectMonoleaf(in: safari)
        let add = safari.buttons["Add to Monoleaf"].firstMatch
        XCTAssertTrue(add.waitForExistence(timeout: 10))
        add.tap()
        XCTAssertTrue(add.waitForNonExistence(timeout: 8))
        app.activate()
        XCTAssertTrue(
            app.webViews.staticTexts["GitHub Markup"].firstMatch.waitForExistence(timeout: 40),
            "Expected the shared GitHub document. " + app.staticTexts.allElementsBoundByIndex
                .prefix(6).map(\.label).joined(separator: ", ")
        )
        app.buttons["Documents"].tap()
        XCTAssertTrue(app.buttons["First.md"].waitForExistence(timeout: 5))
    }

    func testFilesOffersMonoleafAsAMarkdownDefault() throws
    {
        guard ProcessInfo.processInfo.environment["MONOLEAF_LIVE_SHARE"] == "1"
        else
        {
            throw XCTSkip("Enable MONOLEAF_LIVE_SHARE on an English QA simulator.")
        }
        continueAfterFailure = false
        // Use a stable fixture name to avoid accumulating folders during repeated tests.
        let session = "E4068E0C-5C34-49B7-9A22-59CF8F024963"
        let app = XCUIApplication()
        app.launchArguments = [
            "--smoke-test",
            "--mobile-ui-test",
            "--single-file-reference-test",
            "--mobile-test-session",
            session
        ]
        app.launch()
        XCTAssertTrue(app.webViews.staticTexts["Mobile reference example"].firstMatch.waitForExistence(timeout: 15))
        let files = XCUIApplication(bundleIdentifier: "com.apple.DocumentsApp")
        files.launch()
        let file = try findFixture(in: files, session: session)
        file.press(forDuration: 1.2)
        files.buttons["Get Info"].firstMatch.tap()
        try checkDefaultChooser(in: files)
    }

    private func checkDefaultChooser(in files: XCUIApplication) throws
    {
        let chooser = files.descendants(matching: .any)["DOC.itemInfoView.metadata.Always Open With"]
        XCTAssertTrue(chooser.waitForExistence(timeout: 10))
        // Files combines the setting name and current app into one accessibility label.
        if chooser.label == "Always Open With, Monoleaf" || chooser.value as? String == "Monoleaf"
        {
            return
        }
        chooser.tap()
        let choice = files.descendants(matching: .any).matching(
            NSPredicate(format: "label == %@", "Monoleaf")
        ).firstMatch
        XCTAssertTrue(choice.waitForExistence(timeout: 6), "Monoleaf missing from Always Open With")
    }

    private func findFixture(in files: XCUIApplication, session: String) throws -> XCUIElement
    {
        // Navigate from Locations. Spotlight can take minutes to index a new fixture.
        let browse = files.tabBars.buttons["Browse"].firstMatch
        if browse.waitForExistence(timeout: 3)
        {
            browse.tap()
            browse.tap()
        }
        let location = files.descendants(matching: .any).matching(
            NSPredicate(format: "label BEGINSWITH 'On My iPhone' OR label BEGINSWITH 'On My iPad'")
        ).firstMatch
        if !location.waitForExistence(timeout: 3)
        {
            let sidebar = files.buttons.matching(
                NSPredicate(format: "label CONTAINS[c] 'sidebar' OR identifier CONTAINS[c] 'sidebar'")
            ).firstMatch
            if sidebar.exists
            {
                sidebar.tap()
            }
        }
        XCTAssertTrue(
            location.waitForExistence(timeout: 5),
            "Files did not show device locations. " +
                files.navigationBars.buttons.allElementsBoundByIndex.map(\.label).joined(separator: ", ")
        )
        location.tap()
        for folder in ["Monoleaf", "monoleaf-mobile-tests-" + session, "Documents"]
        {
            try selectEntry(folder, in: files).tap()
        }
        return try selectEntry("Guide", in: files)
    }

    private func selectEntry(_ name: String, in files: XCUIApplication) throws -> XCUIElement
    {
        let entry = files.cells.matching(
            NSPredicate(
                format: "label == %@ OR label BEGINSWITH %@ OR label BEGINSWITH %@",
                name,
                name + ",",
                name + ".md"
            )
        ).firstMatch
        for _ in 0 ..< 6
        {
            if entry.waitForExistence(timeout: 1), entry.isHittable
            {
                return entry
            }
            files.collectionViews.firstMatch.swipeUp()
        }
        XCTFail("Files could not locate " + name)
        throw CocoaError(.fileNoSuchFile)
    }

    private func selectMonoleaf(in host: XCUIApplication) throws
    {
        let target = host.descendants(matching: .any).matching(
            NSPredicate(format: "label == %@", "Monoleaf")
        ).firstMatch
        if !target.waitForExistence(timeout: 4) || !target.isHittable
        {
            let more = host.buttons.matching(identifier: "More").allElementsBoundByIndex.last ?? host.buttons["More"]
            XCTAssertTrue(more.waitForExistence(timeout: 4))
            more.tap()
        }
        XCTAssertTrue(target.waitForExistence(timeout: 5))
        target.tap()
    }
}
