// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: ceba0503-cbf8-42ec-bbbd-ac6ce1e37728
// COMPONENT: Contents and numbering preview
// PURPOSE: Show section labels inline or in a shared leading column.
import SwiftUI

/// One shared sample reserves a bounded gutter, including blank title and artifact rows.
struct ContentsEntryLabel: View
{
    let title: String
    let number: String?
    let gutterSample: String
    var indent: CGFloat = 0

    var displayedTitle: String
    {
        guard gutterSample.isEmpty, let number
        else
        {
            return title
        }
        return number + " " + title
    }

    var body: some View
    {
        HStack(alignment: .firstTextBaseline, spacing: 8)
        {
            if !gutterSample.isEmpty
            {
                Text(gutterSample).lineLimit(1).hidden()
                    .overlay(alignment: .leading)
                    {
                        Text(verbatim: number ?? "").lineLimit(1).truncationMode(.middle)
                    }
                    .font(.system(.caption, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)
            }
            Text(verbatim: displayedTitle)
                .padding(.leading, indent)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }
}
