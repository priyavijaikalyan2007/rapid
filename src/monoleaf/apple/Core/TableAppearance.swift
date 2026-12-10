// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 7e806fe0-2e0c-42b5-965f-abdb1d96fa34
// COMPONENT: Bounded table appearance
// PURPOSE: Persist independent region and border options without changing Markdown table semantics.
import Foundation

struct TableAppearance: Codable, Equatable, Sendable
{
    var borderWidth = 1.0
    var innerBorders = true
    var outerBorders = true
    var headerRow = true
    var footerRow = false
    var firstColumn = false
    var lastColumn = false

    init()
    {
    }

    private enum CodingKeys: String, CodingKey
    {
        case borderWidth, innerBorders, outerBorders, headerRow, footerRow, firstColumn, lastColumn
    }

    init(from decoder: Decoder) throws
    {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        borderWidth = try values.decodeIfPresent(Double.self, forKey: .borderWidth) ?? 1
        innerBorders = try values.decodeIfPresent(Bool.self, forKey: .innerBorders) ?? true
        outerBorders = try values.decodeIfPresent(Bool.self, forKey: .outerBorders) ?? true
        headerRow = try values.decodeIfPresent(Bool.self, forKey: .headerRow) ?? true
        footerRow = try values.decodeIfPresent(Bool.self, forKey: .footerRow) ?? false
        firstColumn = try values.decodeIfPresent(Bool.self, forKey: .firstColumn) ?? false
        lastColumn = try values.decodeIfPresent(Bool.self, forKey: .lastColumn) ?? false
        normalize()
    }

    mutating func normalize()
    {
        borderWidth = ReaderPreferences.bound(borderWidth, 0 ... 6, fallback: 1)
    }
}
