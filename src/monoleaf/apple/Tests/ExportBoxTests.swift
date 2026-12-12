// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: f159b362-c516-470c-b07e-84fc8137d2d0
// Created: 2026
// COMPONENT: Complete exported reading-data boxes
// PURPOSE: Keep quotations, metadata and comments inside one portable Markdown boundary.
import Foundation
import Testing
@testable import MonoleafCore

struct ExportBoxTests
{
    @Test(arguments: [ReadingExportLayout.inline, .endSection])
    func entireAnnotationAndNotesAreQuotedTogether(_ layout: ReadingExportLayout) throws
    {
        let source = "# Document\n\nSource text.\n\n"
        let location = SourceLocation(line: 3, endLine: 3, section: "Document")
        let anchor = TextAnchor(
            blockID: "block-1",
            quote: "Source",
            prefix: "",
            suffix: " text.",
            start: 0,
            location: location
        )
        let annotation = ReadingAnnotation(anchors: [anchor], comment: "First line\nSecond line")
        let notes = ReadingNotes(
            annotations: [annotation],
            text: "A **Markdown** note",
            sourceHash: DocumentStamp.make(source)
        )
        let options = ReadingExportOptions(layout: layout)
        let output = try options.render(source: source, notes: notes)
        #expect(output.contains("> **Comment:**\n> \n> First line  \n> Second line"))
        #expect(output.contains("> **Highlighted text:**\n> \n> > Source"))
        #expect(output.contains("> ### Notes\n> \n> > A **Markdown** note"))
        #expect(try GeneratedReadingSections.clean(output).text == source)
    }

    @Test func boxAppearanceSurvivesOldAndNewPreferenceRecords() throws
    {
        let input = Data(
            "{\"exportBorderWidth\":0.5,\"palette\":{\"light\":{\"exportAnnotationBorder\":\"teal\",\"exportNotesBackground\":\"blue\"},\"dark\":{\"exportAnnotationBackground\":\"gray\"}}}"
                .utf8
        )
        let preferences = try JSONDecoder().decode(ReaderPreferences.self, from: input)
        let json = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(preferences)) as? [String: Any])
        #expect(json["exportBorderWidth"] as? Double == 0.5)
        #expect(preferences.palette.light["exportAnnotationBorder"] == "teal")
        #expect(preferences.palette.dark["exportAnnotationBackground"] == "gray")
        let legacy = try JSONDecoder().decode(ReaderPreferences.self, from: Data("{}".utf8))
        let oldJSON = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(legacy)) as? [String: Any])
        #expect(oldJSON["exportBorderWidth"] as? Double == 1)
    }

    @Test(arguments: [false, true])
    func documentInkRemainsReadableOnBothExportSurfaces(_ dark: Bool)
    {
        for swatch in PaletteSwatch.allCases
        {
            var palette = ReaderPalette()
            palette.set(role: .exportAnnotationBackground, choice: swatch.rawValue, dark: dark)
            palette.set(role: .exportNotesBackground, choice: swatch.rawValue, dark: dark)
            let values = palette.resolve(dark: dark)
            for surface in [PaletteRole.exportAnnotationBackground, .exportNotesBackground]
            {
                #expect(PaletteContrast.ratio(values["readerText"] ?? "", values[surface.rawValue] ?? "") >= 4.5)
            }
        }
    }

    @Test func exportBorderWidthKeepsFractionsAndBoundsPersistedInput() throws
    {
        for (input, expected) in [(0.5, 0.5), (-10.0, 0.0), (90.0, 6.0)]
        {
            let data = try JSONSerialization.data(withJSONObject: ["exportBorderWidth": input])
            let value = try JSONDecoder().decode(ReaderPreferences.self, from: data)
            #expect(value.exportBorderWidth == expected)
        }
    }
}
