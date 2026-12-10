// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 327c3ea8-2d3e-4ddc-82b6-fdcb7b7cb082
// COMPONENT: Reading-data migration failures
// PURPOSE: Preserve both copies and explain recovery when local storage cannot migrate.
import Foundation

enum ReadingDataFailure: LocalizedError, Equatable
{
    case conflictingLocations
    case invalidDirectory

    var errorDescription: String?
    {
        switch self
        {
        case .conflictingLocations:
            "Monoleaf found two reading-data folders. Quit all copies of the app and keep both folders as backups. " +
                "Contact support before combining their data. Neither folder was overwritten."
        case .invalidDirectory:
            "Monoleaf cannot open its reading-data folder. Check the Application Support location and folder " +
                "permissions, then reopen the app."
        }
    }
}
