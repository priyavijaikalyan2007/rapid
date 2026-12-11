// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 8796d468-74eb-4607-b2ca-a1df55b6155a
// COMPONENT: Bounded native inspector typography
// PURPOSE: Persist separate annotation and note fonts without replacing editor drafts.
import Foundation

struct InspectorAppearance: Codable, Equatable, Sendable
{
    var annotationFontFamily = "ui-monospace"
    var notesFontFamily = "ui-monospace"
    var annotationSize = 14.0
    var notesSize = 14.0
    var commentHeight = 140.0

    init()
    {
    }

    private enum CodingKeys: String, CodingKey
    {
        case annotationFontFamily, notesFontFamily, annotationSize, notesSize, commentHeight
    }

    init(from decoder: Decoder) throws
    {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        annotationFontFamily = try values.decodeIfPresent(String.self, forKey: .annotationFontFamily) ?? "ui-monospace"
        notesFontFamily = try values.decodeIfPresent(String.self, forKey: .notesFontFamily) ?? "ui-monospace"
        annotationSize = try values.decodeIfPresent(Double.self, forKey: .annotationSize) ?? 14
        notesSize = try values.decodeIfPresent(Double.self, forKey: .notesSize) ?? 14
        commentHeight = try values.decodeIfPresent(Double.self, forKey: .commentHeight) ?? 140
        normalize()
    }

    mutating func normalize()
    {
        annotationFontFamily = ReaderPreferences.safeFamily(annotationFontFamily, fallback: "ui-monospace")
        notesFontFamily = ReaderPreferences.safeFamily(notesFontFamily, fallback: "ui-monospace")
        annotationSize = ReaderPreferences.bound(annotationSize, 9 ... 40, fallback: 14)
        notesSize = ReaderPreferences.bound(notesSize, 9 ... 40, fallback: 14)
        commentHeight = ReaderPreferences.bound(commentHeight, 96 ... 600, fallback: 140)
    }
}
