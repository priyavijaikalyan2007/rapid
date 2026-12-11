// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: fb8609fd-437e-4439-b14f-e39e40937d01
// COMPONENT: Reading inspector appearance contracts
// PURPOSE: Bound font choices and sizes and preserve old reader settings.
import Foundation
import Testing
@testable import MonoleafCore

struct InspectorAppearanceTests
{
    @Test func oldReaderPreferencesUseExistingEditorDefaults() throws
    {
        let settings = try JSONDecoder().decode(ReaderPreferences.self, from: Data("{}".utf8))
        #expect(settings.inspectorAppearance == InspectorAppearance())
        #expect(settings.inspectorAppearance.annotationSize == 14)
        #expect(settings.inspectorAppearance.notesSize == 14)
    }

    @Test func inspectorSettingsRoundTripAndRejectInvalidValues() throws
    {
        var settings = ReaderPreferences()
        settings.inspectorAppearance.annotationFontFamily = "JetBrains Mono"
        settings.inspectorAppearance.notesFontFamily = "Atkinson Hyperlegible"
        settings.inspectorAppearance.annotationSize = 18
        settings.inspectorAppearance.notesSize = 20
        settings.inspectorAppearance.commentHeight = 240
        #expect(try JSONDecoder().decode(ReaderPreferences.self, from: JSONEncoder().encode(settings)) == settings)
        settings.inspectorAppearance.annotationSize = .nan
        settings.inspectorAppearance.notesSize = 900
        settings.inspectorAppearance.commentHeight = -1
        settings.inspectorAppearance.annotationFontFamily = "url(https://invalid.example)"
        settings.normalize()
        #expect(settings.inspectorAppearance.annotationSize == 14)
        #expect(settings.inspectorAppearance.notesSize == 40)
        #expect(settings.inspectorAppearance.commentHeight == 96)
        #expect(settings.inspectorAppearance.annotationFontFamily == "ui-monospace")
    }
}
