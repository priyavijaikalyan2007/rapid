// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: ceba0503-cbf8-42ec-bbbd-ac6ce1e37728
// COMPONENT: Native Contents section gutter
// PURPOSE: Align display-only section labels independently of wrapped heading and artifact titles.
import SwiftUI

/// One shared sample reserves a bounded gutter, including blank title and artifact rows.
struct ContentsEntryLabel: View
{
    let entry: NavigationEntry
    let gutterSample: String
    let inline: Bool

    var body: some View
    {
        HStack(alignment: .firstTextBaseline, spacing: 8)
        {
            if !gutterSample.isEmpty
            {
                Text(gutterSample).lineLimit(1).hidden()
                    .overlay(alignment: .trailing)
                    {
                        Text(entry.sectionLabel ?? "").lineLimit(1).truncationMode(.middle)
                    }
                    .font(.system(.caption, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
            }
            Text(inline && entry.sectionLabel != nil ? (entry.sectionLabel ?? "") + " " + entry.title : entry.title)
                .padding(.leading, CGFloat(max(0, entry.level - 1) * 10))
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }
}
