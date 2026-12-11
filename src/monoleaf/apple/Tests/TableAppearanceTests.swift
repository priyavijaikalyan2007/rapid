// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 0d7446e9-61fa-4500-aa1d-6315d424b33b
// COMPONENT: Extended table and tracking contracts
// PURPOSE: Preserve old preference records and readable region colors with bounded reader controls.
import Foundation
import Testing
@testable import MonoleafCore

struct TableAppearanceTests
{
    @Test func oldRecordsKeepNormalTrackingAndExistingTableBorders() throws
    {
        let preferences = try JSONDecoder().decode(ReaderPreferences.self, from: Data("{}".utf8))
        #expect(preferences.characterSpacing == 0)
        #expect(preferences.tableAppearance == TableAppearance())
        #expect(preferences.tableAppearance.innerBorders && preferences.tableAppearance.outerBorders)
        #expect(!preferences.tableAppearance.footerRow)
        let palette = preferences.palette.resolve(dark: false)
        #expect(palette["firstColumnBackground"] != palette["tableBackground"])
        #expect(palette["lastColumnBackground"] != palette["tableBackground"])
    }

    @Test func headerStylingDefaultsOnAndAnExplicitOffValuePersists() throws
    {
        let legacy = try JSONDecoder().decode(TableAppearance.self, from: Data("{}".utf8))
        #expect(legacy.headerRow)
        var preferences = ReaderPreferences()
        preferences.tableAppearance.headerRow = false
        let restored = try JSONDecoder().decode(ReaderPreferences.self, from: JSONEncoder().encode(preferences))
        #expect(!restored.tableAppearance.headerRow)
    }

    @Test func newPreferencesRoundTripAndNormalize() throws
    {
        var preferences = ReaderPreferences()
        preferences.characterSpacing = 0.08
        preferences.tableAppearance.footerRow = true
        preferences.tableAppearance.firstColumn = true
        preferences.tableAppearance.lastColumn = true
        preferences.tableAppearance.outerBorders = false
        preferences.tableAppearance.borderWidth = 2.5
        let restored = try JSONDecoder().decode(ReaderPreferences.self, from: JSONEncoder().encode(preferences))
        #expect(restored == preferences)
        preferences.characterSpacing = .infinity
        preferences.tableAppearance.borderWidth = .nan
        preferences.normalize()
        #expect(preferences.characterSpacing == 0)
        #expect(preferences.tableAppearance.borderWidth == 1)
        preferences.characterSpacing = 20
        preferences.tableAppearance.borderWidth = -2
        preferences.normalize()
        #expect(preferences.characterSpacing == 0.25)
        #expect(preferences.tableAppearance.borderWidth == 0)
    }

    @Test func everyNewTableInkRemainsReadableAgainstItsRegion() throws
    {
        for dark in [false, true]
        {
            for ink in PaletteSwatch.allCases
            {
                for surface in PaletteSwatch.allCases
                {
                    var palette = ReaderPalette()
                    let pairs: [(PaletteRole, PaletteRole)] = [
                        (.tableHeaderText, .tableHeaderBackground), (.tableFooterText, .tableFooterBackground),
                        (.firstColumnText, .firstColumnBackground), (.lastColumnText, .lastColumnBackground)
                    ]
                    for (text, background) in pairs
                    {
                        palette.set(role: text, choice: ink.rawValue, dark: dark)
                        palette.set(role: background, choice: surface.rawValue, dark: dark)
                    }
                    let resolved = palette.resolve(dark: dark)
                    for (text, background) in pairs
                    {
                        #expect(PaletteContrast.ratio(resolved[text.rawValue]!, resolved[background.rawValue]!) >= 4.5)
                    }
                }
            }
        }
    }
}
