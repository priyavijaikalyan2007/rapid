// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: ea022164-f0d6-45e1-af5c-c81375633b90
// COMPONENT: Saved-reading file indicators
// PURPOSE: Expose separate note and annotation icons with accessible counts.
import SwiftUI

struct ReadingDataBadges: View
{
    let summary: ReadingDataSummary
    var body: some View
    {
        HStack(spacing: 6)
        {
            if summary.annotationCount > 0
            {
                Label("\(summary.annotationCount)", systemImage: "highlighter")
                    .font(.caption).help("\(summary.annotationCount) saved annotations")
                    .accessibilityLabel("\(summary.annotationCount) saved annotations")
            }
            if summary.hasNotes
            {
                Image(systemName: "note.text").help("Saved notes").accessibilityLabel("Saved notes")
            }
        }.foregroundStyle(.secondary)
    }
}
