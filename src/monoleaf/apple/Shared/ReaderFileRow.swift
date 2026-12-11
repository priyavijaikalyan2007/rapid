// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 4229afa0-20fe-4e6d-a215-34f410cb5798
// COMPONENT: Native reading navigation
// PURPOSE: Keep file names prominent and full paths available without dominating file lists.
import SwiftUI

struct ReaderFileRow: View
{
    let title: String
    let path: String
    var summary: ReadingDataSummary? = nil

    var body: some View
    {
        HStack(spacing: 12)
        {
            Image(systemName: "doc.text").font(.title2).foregroundStyle(.secondary).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3)
            {
                Text(title).font(.body.weight(.medium)).foregroundStyle(.primary).lineLimit(2)
                Text(URL(fileURLWithPath: path).deletingLastPathComponent().lastPathComponent)
                    .font(.caption).foregroundStyle(.secondary).lineLimit(1)
            }
            Spacer(minLength: 8)
            if let summary
            {
                ReadingDataBadges(summary: summary)
            }
        }
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle())
        .help(path)
    }
}
