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
}
