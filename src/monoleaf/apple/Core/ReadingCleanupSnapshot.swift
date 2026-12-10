// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 36da3bab-4790-4e46-951a-c3d2f5a75e6c
// COMPONENT: Conditional reading-data cleanup
// PURPOSE: Retain the original app data and selected fields for clear/undo after source export.
import Foundation

struct ReadingCleanupSnapshot: Equatable, Sendable
{
    let notes: ReadingNotes
    let includeAnnotations: Bool
    let includeNotes: Bool
    let documentToken: UUID
    let filename: String

    var hasData: Bool
    {
        (includeAnnotations && !notes.annotations.isEmpty) || (includeNotes && !notes.text.isEmpty)
    }

    var cleared: ReadingNotes
    {
        var result = notes
        if includeAnnotations
        {
            result.annotations = []
        }
        if includeNotes
        {
            result.text = ""
        }
        return result
    }

    func matches(_ value: ReadingNotes, cleared: Bool = false) -> Bool
    {
        let expected = cleared ? self.cleared : notes
        return (!includeAnnotations || value.annotations == expected.annotations) &&
            (!includeNotes || (value.text == expected.text && value.format == expected.format))
    }
}
