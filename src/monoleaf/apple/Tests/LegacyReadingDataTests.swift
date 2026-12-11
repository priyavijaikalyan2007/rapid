// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 74594386-57e6-43ed-9cee-f61a0601069d
// COMPONENT: Previous exported-section compatibility
// PURPOSE: Replace existing reading-data sections with canonical markers without losing author text.
import Testing
@testable import MonoleafCore

struct LegacyReadingDataTests
{
    @Test func replacesThePreviousFooterWithOneCanonicalSection() throws
    {
        let source = "# Author text\n\n<!-- monomark:reading-data:start -->\nOld note\n" +
            "<!-- monomark:reading-data:end -->\nAuthor ending\n"
        let notes = ReadingNotes(annotations: [], text: "New note", format: "plain")
        let result = try AnnotationExporter.render(source: source, notes: notes)
        #expect(result.hasPrefix("# Author text\n\n"))
        #expect(result.hasSuffix("Author ending\n"))
        #expect(!result.contains("Old note"))
        #expect(result.components(separatedBy: "<!-- monoleaf:reading-data:start -->").count == 2)
        #expect(!result.contains("<!-- monomark:"))
    }

    @Test func legacyInlineSectionsRemainReplaceable() throws
    {
        let source = "# Author text\n<!-- monomark:inline:notes:start -->\nOld note\n" +
            "<!-- monomark:inline:notes:end -->\nAfter.\n"
        #expect(try GeneratedReadingSections.clean(source).text == "# Author text\nAfter.\n")
    }

    @Test func duplicateFootersAcrossBothNamesAreRejected() throws
    {
        let source = "<!-- monomark:reading-data:start -->\nOld\n<!-- monomark:reading-data:end -->\n" +
            "<!-- monoleaf:reading-data:start -->\nCurrent\n<!-- monoleaf:reading-data:end -->\n"
        #expect(throws: AnnotationFailure.invalidMarkers)
        {
            try AnnotationExporter.render(source: source, notes: ReadingNotes())
        }
    }
}
