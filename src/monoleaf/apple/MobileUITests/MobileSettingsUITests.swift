// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 40ee0cf8-5a0b-4c9f-bc0b-3b0c8ca1c9d6
// COMPONENT: Adaptive native Settings acceptance
// PURPOSE: Reach focused categories and preserve automatic settings saves across real app launches.
import XCTest

@MainActor
final class MobileSettingsUITests: XCTestCase
{
    func testContentsSectionGutterMatchesTheReaderAndSetting() throws
    {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = [
            "--smoke-test",
            "--mobile-ui-test",
            "--contents-gutter-test",
            "--mobile-test-session",
            UUID().uuidString
        ]
        app.launch()
        showContentsDocument(in: app)
        dismissSidebar(in: app)
        setSectionNumbers(true, in: app)
        showContents(in: app)
        let first = app.buttons["contents-entry-introduction"]
        XCTAssertTrue(first.waitForExistence(timeout: 5))
        let snapshot = XCTAttachment(screenshot: app.screenshot())
        snapshot.name = "Aligned Contents section gutter"
        snapshot.lifetime = .keepAlways
        add(snapshot)
        XCTAssertEqual(first.label, "Section 1, Introduction", app.debugDescription)
        XCTAssertEqual(app.buttons["contents-entry-details"].label, "Section 1.1, Details")
        XCTAssertEqual(app.buttons["contents-entry-contents-example"].label, "Contents example")
        XCTAssertEqual(app.buttons["contents-entry-9-authored"].label, "9. Authored")
        XCTAssertEqual(app.buttons["contents-entry-monoleaf-table-1"].label, "Table 1")
        app.buttons["contents-entry-destination"].tap()
        dismissSidebar(in: app)
        let destination = app.webViews.staticTexts["Destination"].firstMatch
        let reached = expectation(
            for: NSPredicate
            { _, _ in
                destination.exists && destination.isHittable
            },
            evaluatedWith: nil
        )
        wait(for: [reached], timeout: 5)
        setSectionNumbers(false, in: app)
        showContents(in: app)
        XCTAssertTrue(first.waitForExistence(timeout: 5))
        XCTAssertEqual(first.label, "Introduction")
    }

    func testReplaceAuthoredSectionNumbers() throws
    {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = [
            "--smoke-test", "--mobile-ui-test", "--contents-gutter-test", "--mobile-test-session", UUID().uuidString
        ]
        app.launch()
        showContentsDocument(in: app)
        dismissSidebar(in: app)
        openSettings(in: app)
        select("Reading layout", in: app)
        for identifier in ["hide-section-numbers", "show-section-numbers"]
        {
            let toggle = app.switches[identifier]
            reveal(toggle, in: app)
            toggle.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.5)).tap()
            XCTAssertEqual(toggle.value as? String, "1")
        }
        chooseOption("section-scheme", choice: "Mixed hierarchy", in: app)
        app.buttons["Done"].tap()
        XCTAssertTrue(app.webViews.staticTexts["Contents example"].waitForExistence(timeout: 10))
        let sample = XCTAttachment(screenshot: app.screenshot())
        sample.name = "Inline numbers in the reader"
        sample.lifetime = .keepAlways
        add(sample)
        showContents(in: app)
        let authored = app.buttons["contents-entry-9-authored"]
        XCTAssertTrue(authored.waitForExistence(timeout: 5))
        XCTAssertEqual(authored.label, "Section C, Authored")
        XCTAssertEqual(app.buttons["contents-entry-details"].label, "Section A.I, Details")
        XCTAssertEqual(app.buttons["contents-entry-contents-example"].label, "Contents example")
    }

    private func setSectionNumbers(_ value: Bool, in app: XCUIApplication)
    {
        openSettings(in: app)
        select("Reading layout", in: app)
        let control = app.switches["show-section-numbers"]
        reveal(control, in: app)
        if (control.value as? String == "1") != value
        {
            control.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.5)).tap()
        }
        XCTAssertEqual(control.value as? String, value ? "1" : "0")
        if value
        {
            chooseOption("section-placement", choice: "Gutter", in: app)
        }
        app.buttons["Done"].tap()
    }

    private func showContentsDocument(in app: XCUIApplication)
    {
        if !app.buttons["Contents.md"].exists || !app.buttons["Contents.md"].isHittable
        {
            app.buttons["reader-sidebar-toggle"].tap()
        }
        app.buttons["Files"].firstMatch.tap()
        let file = app.buttons["Contents.md"]
        XCTAssertTrue(file.waitForExistence(timeout: 5))
        file.tap()
        XCTAssertTrue(app.webViews.staticTexts["Contents example"].waitForExistence(timeout: 10))
        showContents(in: app)
    }

    private func showContents(in app: XCUIApplication)
    {
        let contents = app.buttons["Contents"].firstMatch
        if !contents.exists || !contents.isHittable
        {
            app.buttons["reader-sidebar-toggle"].tap()
        }
        XCTAssertTrue(contents.waitForExistence(timeout: 5))
        contents.tap()
    }

    private func dismissSidebar(in app: XCUIApplication)
    {
        if app.buttons["Done"].exists
        {
            app.buttons["Done"].tap()
        }
        else
        {
            app.buttons["reader-sidebar-toggle"].tap()
        }
    }

    func testPreviewSizeChoiceSurvivesRelaunch() throws
    {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--smoke-test", "--mobile-ui-test", "--mobile-test-session", UUID().uuidString]
        app.launch()
        openSettings(in: app)
        select("Navigation", in: app)
        let choice = app.switches["preview-remember-size"]
        reveal(choice, in: app)
        XCTAssertEqual(choice.value as? String, "1")
        choice.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.5)).tap()
        app.terminate()
        app.launch()
        openSettings(in: app)
        select("Navigation", in: app)
        reveal(choice, in: app)
        XCTAssertEqual(choice.value as? String, "0")
        XCTAssertTrue(app.steppers["preview-default-width"].exists)
        XCTAssertTrue(app.steppers["preview-default-height"].exists)
    }

    func testExportChoicesSurviveCancelAndRelaunch() throws
    {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--smoke-test", "--mobile-ui-test", "--mobile-test-session", UUID().uuidString]
        app.launch()
        openReadingExport(in: app)
        app.switches["export-notes"].coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.5)).tap()
        app.switches["export-timestamps"].coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.5)).tap()
        chooseOption("export-destination", choice: "Annotated document copy", in: app)
        chooseOption("export-layout", choice: "Inline after highlighted blocks", in: app)
        app.buttons["Cancel"].tap()
        openReadingExport(in: app)
        XCTAssertEqual(app.switches["export-notes"].value as? String, "0")
        app.terminate()
        app.launch()
        openReadingExport(in: app)
        XCTAssertEqual(app.switches["export-notes"].value as? String, "0")
        XCTAssertEqual(app.switches["export-timestamps"].value as? String, "1")
        let destination = app.descendants(matching: .any).matching(identifier: "export-destination").firstMatch
        XCTAssertTrue(destination.label
            .contains("Annotated document copy") || (destination.value as? String) == "Annotated document copy")
        let layout = app.descendants(matching: .any).matching(identifier: "export-layout").firstMatch
        XCTAssertTrue(layout.label
            .contains("Inline after highlighted blocks") || (layout.value as? String) ==
            "Inline after highlighted blocks")
        app.buttons["Cancel"].tap()
    }

    private func openReadingExport(in app: XCUIApplication)
    {
        XCTAssertTrue(app.webViews.staticTexts["Mobile first document"].waitForExistence(timeout: 15))
        app.buttons["Document Actions"].tap()
        app.buttons["Export and Print"].tap()
        app.buttons["Export Reading Data…"].tap()
        XCTAssertTrue(app.buttons["Cancel"].waitForExistence(timeout: 5))
    }

    private func chooseOption(_ identifier: String, choice: String, in app: XCUIApplication)
    {
        let picker = app.descendants(matching: .any).matching(identifier: identifier).firstMatch
        reveal(picker, in: app)
        picker.tap()
        let option = app.descendants(matching: .any).matching(identifier: choice).firstMatch
        XCTAssertTrue(option.waitForExistence(timeout: 5))
        option.tap()
    }

    func testSectionGutterPersistsAcrossLaunches() throws
    {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--smoke-test", "--mobile-ui-test", "--mobile-test-session", UUID().uuidString]
        app.launch()
        openSettings(in: app)
        select("Reading layout", in: app)
        let section = app.switches["show-section-numbers"]
        reveal(section, in: app)
        XCTAssertEqual(section.value as? String, "0")
        section.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.5)).tap()
        XCTAssertEqual(section.value as? String, "1")
        let placement = app.descendants(matching: .any).matching(identifier: "section-placement").firstMatch
        reveal(placement, in: app)
        XCTAssertTrue(
            placement.label.contains("Inline") || placement.value as? String == "Inline",
            placement.debugDescription
        )
        chooseOption("section-placement", choice: "Gutter", in: app)
        app.terminate()
        app.launch()
        openSettings(in: app)
        select("Reading layout", in: app)
        reveal(section, in: app)
        XCTAssertEqual(section.value as? String, "1")
        XCTAssertEqual(app.switches["Show source line numbers"].value as? String, "0")
        reveal(placement, in: app)
        XCTAssertTrue(
            placement.label.contains("Gutter") || placement.value as? String == "Gutter",
            placement.debugDescription
        )
        let preview = app.otherElements["§ 1.1 Level 2"]
        reveal(preview, in: app)
        let capture = XCTAttachment(screenshot: app.screenshot())
        capture.name = "Left-aligned gutter preview"
        capture.lifetime = .keepAlways
        add(capture)
        app.buttons["Done"].tap()
    }

    func testExportBoxAppearancePersistsAcrossLaunches() throws
    {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--smoke-test", "--mobile-ui-test", "--mobile-test-session", UUID().uuidString]
        app.launch()
        openSettings(in: app)
        select("Annotations", in: app)
        let decrement = app.buttons["export-box-border-width-Decrement"]
        reveal(decrement, in: app)
        decrement.tap()
        let border = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Annotation box border,'")).firstMatch
        reveal(border, in: app)
        border.tap()
        let teal = app.descendants(matching: .any).matching(identifier: "Teal").firstMatch
        XCTAssertTrue(teal.waitForExistence(timeout: 5))
        teal.tap()
        app.terminate()
        app.launch()
        openSettings(in: app)
        select("Annotations", in: app)
        reveal(decrement, in: app)
        XCTAssertEqual(Double(app.steppers["export-box-border-width"].value as? String ?? ""), 0.5)
        reveal(border, in: app)
        XCTAssertTrue(border.label.contains("Teal"))
        let capture = XCTAttachment(screenshot: app.screenshot())
        capture.name = "Persisted exported reading-data appearance"
        capture.lifetime = .keepAlways
        add(capture)
        app.buttons["Done"].tap()
    }

    private func reveal(_ element: XCUIElement, in app: XCUIApplication)
    {
        SettingsNavigation.reveal(element, in: app)
    }

    func testExportCleanupPolicyPersistsAcrossLaunches() throws
    {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--smoke-test", "--mobile-ui-test", "--mobile-test-session", UUID().uuidString]
        app.launch()
        openSettings(in: app)
        select("Annotations", in: app)
        let picker = app.buttons["export-cleanup-policy"]
        XCTAssertTrue(picker.waitForExistence(timeout: 5))
        picker.tap()
        app.buttons["Always"].tap()
        app.terminate()
        app.launch()
        openSettings(in: app)
        select("Annotations", in: app)
        XCTAssertTrue(picker.waitForExistence(timeout: 5))
        XCTAssertTrue(picker.label.contains("Always") || picker.value as? String == "Always")
        picker.tap()
        app.buttons["Ask every time"].tap()
        let capture = XCTAttachment(screenshot: app.screenshot())
        capture.name = "Post-export cleanup policy in Settings"
        capture.lifetime = .keepAlways
        add(capture)
    }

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

    func testAccessiblePalettePersistsWithoutDone() throws
    {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--smoke-test", "--mobile-ui-test", "--mobile-test-session", UUID().uuidString]
        app.launch()
        openSettings(in: app)
        select("Appearance", in: app)
        app.buttons["Customize Colors…"].tap()
        app.buttons["Apply Preset"].tap()
        app.buttons["Blue / Amber"].tap()
        let enhanced = app.switches["palette-enhanced-contrast"]
        XCTAssertTrue(enhanced.waitForExistence(timeout: 5))
        XCTAssertEqual(enhanced.value as? String, "1")
        app.terminate()
        app.launch()
        openSettings(in: app)
        select("Appearance", in: app)
        app.buttons["Customize Colors…"].tap()
        XCTAssertEqual(enhanced.value as? String, "1")
        let capture = XCTAttachment(screenshot: app.screenshot())
        capture.name = "Accessible reader palette preview"
        capture.lifetime = .keepAlways
        add(capture)
    }

    func testTableContrastGuidanceStaysAboveFooter() throws
    {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--smoke-test", "--mobile-ui-test", "--mobile-test-session", UUID().uuidString]
        app.launch()
        openSettings(in: app)
        select("Tables", in: app)
        let guidance = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH 'Text colors keep at least'"))
            .firstMatch
        for _ in 0 ..< 4
        {
            app.swipeUp()
        }
        XCTAssertTrue(guidance.exists)
        XCTAssertTrue(guidance.isHittable)
        XCTAssertLessThan(guidance.frame.maxY, app.buttons["Done"].frame.minY)
        let capture = XCTAttachment(screenshot: app.screenshot())
        capture.name = "Table guidance above reserved Settings footer"
        capture.lifetime = .keepAlways
        add(capture)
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
        let lineSpacing = app.sliders["line-spacing"]
        for _ in 0 ..< 4 where !lineSpacing.isHittable
        {
            app.swipeUp()
        }
        XCTAssertTrue(lineSpacing.isHittable)
        lineSpacing.adjust(toNormalizedSliderPosition: 0.75)
        let savedSpacing = lineSpacing.value as? String
        // Termination with the sheet open verifies automatic model-owned saving, without pressing Done.
        app.terminate()
        app.launch()
        openSettings(in: app)
        select("Tables", in: app)
        XCTAssertEqual(footer.value as? String, "1")
        select("Text size", in: app)
        for _ in 0 ..< 8 where !lineSpacing.isHittable
        {
            app.swipeUp()
        }
        let characterSpacing = app.steppers.matching(NSPredicate(format: "label BEGINSWITH 'Character spacing:'"))
            .firstMatch
        XCTAssertEqual(Double(characterSpacing.value as? String ?? ""), 0.01)
        XCTAssertEqual(lineSpacing.value as? String, savedSpacing)
        app.buttons["Done"].tap()
    }

    func testHeaderRowStylingHasItsOwnPersistentSwitch() throws
    {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--smoke-test", "--mobile-ui-test", "--mobile-test-session", UUID().uuidString]
        app.launch()
        openSettings(in: app)
        select("Tables", in: app)
        let header = app.switches["Style header row"]
        XCTAssertTrue(header.waitForExistence(timeout: 5))
        XCTAssertEqual(header.value as? String, "1")
        header.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.5)).tap()
        app.buttons["Done"].tap()
        app.terminate()
        app.launch()
        openSettings(in: app)
        select("Tables", in: app)
        XCTAssertEqual(header.value as? String, "0")
        XCTAssertEqual(app.switches["Style the final row as a footer"].value as? String, "0")
        app.buttons["Done"].tap()
    }

    func testAttributionLabelsCanBeEditedBeforeOptingInAndPersistWithSpaces() throws
    {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--smoke-test", "--mobile-ui-test", "--mobile-test-session", UUID().uuidString]
        app.launch()
        openSettings(in: app)
        select("Annotations", in: app)
        let capture = app.switches["Record author and device labels"]
        reveal(capture, in: app)
        XCTAssertTrue(capture.waitForExistence(timeout: 5))
        XCTAssertEqual(capture.value as? String, "0")
        editLabel("Author label", value: "Alice Reader", in: app)
        app.buttons["Done"].tap()
        openSettings(in: app)
        select("Annotations", in: app)
        editLabel("Device label", value: "Review Tablet", in: app)
        app.buttons["Done"].tap()
        app.terminate()
        app.launch()
        openSettings(in: app)
        select("Annotations", in: app)
        reveal(app.textFields["Device label"], in: app)
        XCTAssertEqual(capture.value as? String, "0")
        XCTAssertEqual(app.textFields["Author label"].value as? String, "Alice Reader")
        XCTAssertEqual(app.textFields["Device label"].value as? String, "Review Tablet")
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "Editable attribution labels with recording off"
        attachment.lifetime = .keepAlways
        add(attachment)
        app.buttons["Done"].tap()
    }

    private func editLabel(_ title: String, value: String, in app: XCUIApplication)
    {
        let field = app.textFields[title]
        reveal(field, in: app)
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        XCTAssertTrue(field.isEnabled)
        field.tap()
        field.typeText(value)
        XCTAssertEqual(field.value as? String, value)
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
