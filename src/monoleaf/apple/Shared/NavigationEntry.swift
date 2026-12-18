// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: 7e243e6a-daff-4e27-8222-449a70985b4d
// Created: 2026
// COMPONENT: Monoleaf native UI
// PURPOSE: Model heading and object navigation in the native sidebar.
// RELATES: Monoleaf product and implementation specifications
// FLOW: Native command -> session -> validated renderer bridge.

import Foundation

/// Navigation indexes come from the same parse that produces visible document blocks.
struct NavigationEntry: Identifiable, Decodable
{
    var id: String
    var title: String
    var kind: String
    var level: Int
    var parent: String?
    var blockID: String
    var sectionNumber: String?
    var displayLabel: String?

    /// The renderer omits automatic labels for document titles and authored numeric prefixes.
    var sectionLabel: String?
    {
        guard kind == "heading", let sectionNumber, !sectionNumber.isEmpty
        else
        {
            return nil
        }
        return displayLabel ?? ("§ " + sectionNumber)
    }

    /// A bounded monospace sample gives every native row the same column without measuring every row.
    static func gutterSample(in entries: [NavigationEntry]) -> String
    {
        let count = entries.reduce(0)
        {
            max($0, $1.sectionLabel?.count ?? 0)
        }
        return gutterSample(length: count)
    }

    static func gutterSample(length: Int) -> String
    {
        String(repeating: "0", count: min(12, length))
    }
}
