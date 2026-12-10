// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 26bb76d5-e9d0-4497-b8c0-ec87e73f9718
// COMPONENT: Reader palette contracts
// PURPOSE: Verify adaptive swatches, contrast, independent modes, and preference recovery.
import Foundation
import Testing
@testable import MonoleafCore

struct PaletteTests
{
    @Test func defaultPalettesCoverEveryRole() throws
    {
        let palette = ReaderPalette()
        for dark in [false, true]
        {
            #expect(palette.resolve(dark: dark).count == PaletteRole.allCases.count)
            #expect(palette.resolve(dark: dark)["heading1"] != palette.resolve(dark: !dark)["heading1"])
        }
    }

    @Test func swatchesStayReadableAgainstEverySurface() throws
    {
        for dark in [false, true]
        {
            for foreground in PaletteSwatch.allCases
            {
                for background in PaletteSwatch.allCases
                {
                    var palette = ReaderPalette()
                    palette.set(role: .tableText, choice: foreground.rawValue, dark: dark)
                    for role in [PaletteRole.tableBackground, .tableHeaderBackground, .rowAlternate, .columnAlternate]
                    {
                        palette.set(role: role, choice: background.rawValue, dark: dark)
                    }
                    let values = palette.resolve(dark: dark)
                    for role in ["tableBackground", "tableHeaderBackground", "rowAlternate", "columnAlternate"]
                    {
                        #expect(PaletteContrast.ratio(values["tableText"]!, values[role]!) >= 4.5)
                    }
                }
            }
        }
    }

    @Test func changesAndResetAffectOnlyTheChosenMode() throws
    {
        var palette = ReaderPalette()
        let dark = palette.resolve(dark: true)
        let original = palette.resolve(dark: false)
        palette.set(role: .heading1, choice: "purple", dark: false)
        #expect(palette.resolve(dark: false)["heading1"] != original["heading1"])
        #expect(palette.resolve(dark: true) == dark)
        palette.reset(dark: false)
        #expect(palette.resolve(dark: false) == original)
    }

    @Test func untrustedChoicesAreRemovedBeforeUse() throws
    {
        var palette = ReaderPalette()
        palette.light = ["heading1": "url(https://example.invalid)", "unknown": "blue"]
        palette.dark = ["equation": "teal"]
        palette.normalize()
        #expect(palette.light.isEmpty)
        #expect(palette.dark["equation"] == "teal")
        #expect(palette.resolve(dark: false) == ReaderPalette().resolve(dark: false))
    }

    @Test func preferencesPreservePalettesAndRecoverOlderRecords() throws
    {
        var preferences = ReaderPreferences()
        preferences.palette.set(role: .caption, choice: "purple", dark: true)
        let data = try JSONEncoder().encode(preferences)
        let restored = try JSONDecoder().decode(ReaderPreferences.self, from: data)
        #expect(restored.palette == preferences.palette)
        #expect(try JSONDecoder().decode(ReaderPreferences.self, from: Data("{}".utf8)).palette == ReaderPalette())
    }

    @Test func presetsAndContrastHaveDeterministicResults() throws
    {
        var palette = ReaderPalette()
        palette.preset("forest", dark: false)
        #expect(palette.choice(role: .heading1, dark: false) == "green")
        palette.preset("neutral", dark: true)
        #expect(palette.choice(role: .heading2, dark: true) == "neutral")
        palette.preset("invalid", dark: false)
        #expect(palette.resolve(dark: false) == ReaderPalette().resolve(dark: false))
        #expect(abs(PaletteContrast.ratio("#000000", "#ffffff") - 21) < 0.001)
        #expect(PaletteContrast.ratio("invalid", "#ffffff") == 1)
    }

    @Test(arguments: ["blue-amber", "grayscale", "high-contrast"])
    func accessiblePresetsKeepEnhancedTextContrast(_ name: String) throws
    {
        for dark in [false, true]
        {
            var palette = ReaderPalette()
            palette.preset(name, dark: dark)
            let values = palette.resolve(dark: dark)
            let background = try #require(values["readerBackground"])
            for role in ["readerText", "linkText", "heading1", "heading2", "heading3", "caption", "equation"]
            {
                #expect(PaletteContrast.ratio(try #require(values[role]), background) >= 7)
            }
            for (foreground, surface) in [
                ("tableText", "tableBackground"), ("tableText", "rowAlternate"),
                ("tableText", "columnAlternate"), ("tableHeaderText", "tableHeaderBackground"),
                ("tableFooterText", "tableFooterBackground"), ("firstColumnText", "firstColumnBackground"),
                ("lastColumnText", "lastColumnBackground"), ("calloutText", "calloutBackground")
            ]
            {
                #expect(PaletteContrast.ratio(try #require(values[foreground]), try #require(values[surface])) >= 7)
            }
        }
    }

    @Test func blueAmberPresetUsesNoRedGreenPair() throws
    {
        var palette = ReaderPalette()
        palette.preset("blue-amber", dark: false)
        #expect(palette.choice(role: .tableHeaderBackground, dark: false) == "blue")
        #expect(palette.choice(role: .tableFooterBackground, dark: false) == "orange")
        #expect(!palette.light.values.contains("red"))
        #expect(!palette.light.values.contains("green"))
    }

    @Test func grayscalePresetHasEqualRGBChannels() throws
    {
        var palette = ReaderPalette()
        for dark in [false, true]
        {
            palette.preset("grayscale", dark: dark)
            for value in palette.resolve(dark: dark).values
            {
                let digits = Array(value.dropFirst())
                #expect(Array(digits[0 ... 1]) == Array(digits[2 ... 3]))
                #expect(Array(digits[2 ... 3]) == Array(digits[4 ... 5]))
            }
        }
    }

    @Test func enhancedPalettesPersistAndOlderChoicesStillDecode() throws
    {
        var palette = ReaderPalette()
        palette.preset("high-contrast", dark: true)
        let data = try JSONEncoder().encode(palette)
        let reopened = try JSONDecoder().decode(ReaderPalette.self, from: data)
        #expect(reopened == palette)
        #expect(reopened.enhancedContrast(dark: true))
        #expect(!reopened.enhancedContrast(dark: false))
        let legacy = try JSONDecoder().decode(ReaderPalette.self, from: Data(
            #"{"light":{"heading1":"purple"},"dark":{"caption":"teal"}}"#.utf8
        ))
        #expect(legacy.choice(role: .heading1, dark: false) == "purple")
        #expect(!legacy.enhancedContrast(dark: false))
        palette.reset(dark: true)
        #expect(!palette.enhancedContrast(dark: true))
    }

    @Test func systemContrastKeepsEveryTextRoleReadable()
    {
        for dark in [false, true]
        {
            let values = ReaderPalette().resolve(dark: dark, increasedContrast: true)
            for role in PaletteRole.allCases where !role.isSurface
            {
                let surfaces: [PaletteRole]
                switch role
                {
                case .tableHeaderText: surfaces = [.tableHeaderBackground]
                case .tableFooterText: surfaces = [.tableFooterBackground]
                case .firstColumnText: surfaces = [.firstColumnBackground]
                case .lastColumnText: surfaces = [.lastColumnBackground]
                case .calloutText, .calloutBorder: surfaces = [.calloutBackground]
                case .tableText: surfaces = [.tableBackground, .rowAlternate, .columnAlternate]
                default: surfaces = PaletteRole.allCases.filter(\.isSurface)
                }
                for surface in surfaces
                {
                    #expect(PaletteContrast.ratio(values[role.rawValue]!, values[surface.rawValue]!) >= 7)
                }
            }
        }
    }
}
