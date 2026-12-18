// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: c68fe841-14e9-4536-94fd-2c9c08402d55
// COMPONENT: Reader settings persistence tests
// PURPOSE: Preserve complete reader settings in an isolated application preferences domain.
import Foundation
import Testing
@testable import MonoleafCore

struct ReaderPreferencesPersistenceTests
{
    @Test func sectionNumbersStartInlineWithoutEnablingNumbering()
    {
        let reader = ReaderPreferences()
        #expect(reader.sections.inline && !reader.showSectionNumbers)
    }

    @Test func savedGutterRestoresTheDisplayedDecimalPreview() throws
    {
        var reader = ReaderPreferences()
        reader.sections.inline = false
        let saved = try JSONEncoder().encode(reader)
        let restored = try JSONDecoder().decode(ReaderPreferences.self, from: saved)
        #expect(!restored.sections.inline)
        #expect(restored.sections.samples.prefix(3) == ["§ 1", "§ 1.1", "§ 1.1.1"])
    }

    @Test func numberingMigratesAndRetainsTheCustomScheme() throws
    {
        let old = Data(#"{"showSectionNumbers":true}"#.utf8)
        var reader = try JSONDecoder().decode(ReaderPreferences.self, from: old)
        #expect(reader.showSectionNumbers)
        #expect(reader.sections.inline)
        #expect(!reader.sections.hide)
        #expect(reader.sections.samples.prefix(3) == ["1", "1.1", "1.1.1"])
        reader.sections.scheme = "Custom"
        reader.sections.hide = true
        reader.sections.inline = true
        reader.sections.detection = "custom"
        reader.sections.patterns = "[Part {n}]"
        reader.sections.custom = [SectionLevel(style: "A"), SectionLevel(style: "I", parents: false, suffix: ".")]
        reader.normalize()
        let saved = try JSONEncoder().encode(reader)
        let restored = try JSONDecoder().decode(ReaderPreferences.self, from: saved)
        #expect(restored == reader)
        #expect(restored.sections.samples.prefix(3) == ["A", "I.", "A.I.1"])
        #expect(!restored.sections.hasInvalidPatterns)
    }

    @Test func numberingPresetsAndBounds() throws
    {
        var options = SectionNumbering()
        let expected = ["1.1.1", "A.1.1", "I.1.1", "1.", "(i)", "A.I.1"]
        for (scheme, sample) in zip(SectionNumbering.schemes, expected)
        {
            options.scheme = scheme
            #expect(options.samples[2] == sample)
        }
        options.custom[0].style = "invalid"
        options.custom[0].prefix = String(repeating: "X", count: 50)
        options.patterns = "missing placeholder"
        options.normalize()
        #expect(options.custom[0].style == "1")
        #expect(options.custom[0].prefix.count == 16)
        #expect(options.hasInvalidPatterns)
    }

    @Test func sourceLineNumbersSurviveReopeningDefaults() throws
    {
        let name = "monoleaf-settings-test-\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        var preferences = ReaderPreferences()
        preferences.showLineNumbers = true

        try preferences.store(in: defaults)
        let reopened = try #require(UserDefaults(suiteName: name))

        #expect(ReaderPreferences.forDocument(
            saved: nil, defaultsData: reopened.data(forKey: "reader-defaults")
        ).showLineNumbers)
    }

    @Test func completeSettingsSurviveReopeningDefaults() throws
    {
        let name = "monoleaf-settings-test-\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        let preferences = completeSettings()

        try preferences.store(in: defaults)
        let reopened = try #require(UserDefaults(suiteName: name))

        #expect(ReaderPreferences.forDocument(
            saved: nil, defaultsData: reopened.data(forKey: "reader-defaults")
        ) == preferences)
    }

    private func completeSettings() -> ReaderPreferences
    {
        var preferences = ReaderPreferences()
        preferences.fontFamily = "JetBrains Mono"
        preferences.headingFontFamily = "Atkinson Hyperlegible"
        preferences.codeFontFamily = "Menlo"
        preferences.tableFontFamily = "Monaco"
        preferences.captionFontFamily = "Courier"
        preferences.bodySize = 19
        preferences.headingSizes = [36, 31, 27, 23, 19, 17]
        preferences.codeSize = 16
        preferences.tableSize = 17
        preferences.captionSize = 15
        preferences.characterSpacing = 0.12
        preferences.tableAppearance.headerRow = false
        preferences.tableAppearance.footerRow = true
        preferences.tableAppearance.firstColumn = true
        preferences.tableAppearance.borderWidth = 3
        preferences.inspectorAppearance.annotationFontFamily = "Menlo"
        preferences.inspectorAppearance.notesFontFamily = "Courier"
        preferences.inspectorAppearance.annotationSize = 22
        preferences.inspectorAppearance.notesSize = 20
        preferences.inspectorAppearance.commentHeight = 260
        preferences.lineHeight = 1.8
        preferences.pageWidth = 800
        preferences.autoReload = false
        preferences.showLineNumbers = true
        preferences.preserveLineBreaks = true
        preferences.implicitFileLinks = true
        preferences.implicitSectionLinks = true
        preferences.layoutMode = "pages"
        preferences.paperSize = "a4"
        preferences.columnBanding = true
        preferences.palette.preset("forest", dark: true)
        preferences.palette.preset("ocean", dark: false)
        return preferences
    }

    @Test func persistedSettingsNormalizeBeforeEncoding() throws
    {
        let name = "monoleaf-settings-test-\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        var preferences = ReaderPreferences()
        preferences.bodySize = .nan
        preferences.layoutMode = "invalid"

        try preferences.store(in: defaults)

        #expect(ReaderPreferences.forDocument(
            saved: nil, defaultsData: defaults.data(forKey: "reader-defaults")
        ) == ReaderPreferences())
    }

    @Test func restoredTabsUseFreshSameDocumentPreferences()
    {
        var snapshot = ReadingState(id: "same", path: "/tmp/Example.md", accessedAt: 10)
        snapshot.preferences = ReaderPreferences()
        var checkpoint = snapshot
        checkpoint.updatedAt = 20
        checkpoint.preferences?.characterSpacing = 0.12
        #expect(ReadingState.latestForRestore(snapshot: snapshot, stored: checkpoint) == checkpoint)
        #expect(ReadingState.latestForRestore(snapshot: checkpoint, stored: snapshot) == checkpoint)
        #expect(ReadingState.latestForRestore(snapshot: nil, stored: checkpoint) == checkpoint)
        #expect(ReadingState.latestForRestore(snapshot: snapshot, stored: nil) == snapshot)
    }

    @Test func restorationDoesNotReplaceAnUnrelatedSnapshot()
    {
        let snapshot = ReadingState(id: "first", path: "/tmp/First.md", accessedAt: 10)
        let unrelated = ReadingState(id: "second", path: "/tmp/Second.md", accessedAt: 20)
        #expect(ReadingState.latestForRestore(snapshot: snapshot, stored: unrelated) == snapshot)
    }

    @Test func freshSettingsKeepAnExplicitTabsReadingPosition()
    {
        var tab = ReadingState(id: "same", path: "/tmp/Example.md", accessedAt: 10)
        tab.zoom = 1.4
        tab.anchor = "chapter"
        tab.offset = 80
        tab.preferences = ReaderPreferences()
        var checkpoint = tab
        checkpoint.updatedAt = 20
        checkpoint.zoom = 1
        checkpoint.anchor = ""
        checkpoint.offset = 0
        checkpoint.preferences?.characterSpacing = 0.12
        let restored = ReadingState.latestForRestore(snapshot: tab, stored: checkpoint)
        #expect(restored?.zoom == tab.zoom)
        #expect(restored?.anchor == tab.anchor)
        #expect(restored?.offset == tab.offset)
        #expect(restored?.preferences == checkpoint.preferences)
    }

    @Test func sectionGutterChoiceDecodesAndEncodesWithoutChangingSourceLineChoice() throws
    {
        let input = Data("{\"showSectionNumbers\":true,\"showLineNumbers\":false}".utf8)
        let preferences = try JSONDecoder().decode(ReaderPreferences.self, from: input)
        let json = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(preferences)) as? [String: Any])
        #expect(json["showSectionNumbers"] as? Bool == true)
        #expect(preferences.showLineNumbers == false)
        let legacy = try JSONDecoder().decode(ReaderPreferences.self, from: Data("{}".utf8))
        let oldJSON = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(legacy)) as? [String: Any])
        #expect(oldJSON["showSectionNumbers"] as? Bool == false)
    }
}
