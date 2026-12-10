// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 4fbc3865-8165-4326-9523-7f56d474c0fe
// COMPONENT: Saved-reading metadata
// PURPOSE: Describe saved annotations and notes without reading source or decoding annotation payloads.
import Foundation

struct ReadingDataSummary: Equatable, Identifiable, Sendable
{
    let id: String
    let path: String
    let annotationCount: Int
    let hasNotes: Bool
    var title: String
    {
        URL(fileURLWithPath: path).lastPathComponent
    }
}

enum ReadingDataFilter: String, CaseIterable, Identifiable, Sendable
{
    case all = "All reading data"
    case annotations = "Annotations"
    case notes = "Notes"
    var id: String
    {
        rawValue
    }
}

struct WorkspaceReadingSummary: Identifiable, Sendable
{
    let record: WorkspaceRecord
    let fileCount: Int
    let annotationCount: Int
    let notesFileCount: Int
    var id: String
    {
        record.id
    }
}

struct WorkspaceReadingPage: Sendable
{
    let records: [WorkspaceReadingSummary]
    let nextOffset: Int?
}
