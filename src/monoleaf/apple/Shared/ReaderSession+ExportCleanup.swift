// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 2c9af8da-4885-473f-a3a3-b662a70023fe
// COMPONENT: Successful write-back cleanup
// PURPOSE: Clear only the exported snapshot and preserve edits made while a file is written.
import Foundation

extension ReaderSession
{
    func readingDataWasWrittenBack(_ snapshot: ReadingCleanupSnapshot) async
    {
        guard snapshot.hasData, snapshot.documentToken == annotations.documentToken
        else
        {
            return
        }
        switch preferences.exportCleanup
        {
        case .never: return
        case .ask: pendingExportCleanup = snapshot
        case .always: await clearExportedData(snapshot)
        }
    }

    func clearExportedData(_ snapshot: ReadingCleanupSnapshot) async
    {
        pendingExportCleanup = nil
        guard await annotations.drain(), annotations.clearExportedData(snapshot)
        else
        {
            message = "The file was exported. Newer app reading data was kept."
            return
        }
        if await annotations.drain()
        {
            message = "Exported reading data cleared from Monoleaf. Undo Cleanup restores it."
        }
        else
        {
            message = "The file was exported. App reading data changed and could not be cleared."
        }
    }
}
