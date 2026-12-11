// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: dba1a744-b8c4-48d6-8e7f-a042f657cf50
// COMPONENT: Restored reading-state relocation
// PURPOSE: Update app-owned paths without changing document identity, preferences or bookmark bytes.
import Foundation

extension ReadingState
{
    func relocated(from previous: URL, to directory: URL) -> Self
    {
        var state = self
        state.path = ReadingDataDirectory.relocatedPath(path, from: previous, to: directory)
        state.rootPath = rootPath.map
        {
            ReadingDataDirectory.relocatedPath($0, from: previous, to: directory)
        }
        return state
    }
}
