// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 9b1768c3-9f61-49c2-82f4-0f0ba7a0d871
// COMPONENT: Reading inspector presentation state
// PURPOSE: Keep filtering, expansion and note-search navigation separate from ordered persistence.
import Foundation

extension AnnotationController
{
    var filteredRecords: [ReadingAnnotation]
    {
        guard !annotationQuery.isEmpty
        else
        {
            return records
        }
        return records.filter
        { record in
            record.comment.range(of: annotationQuery, options: [.caseInsensitive, .diacriticInsensitive]) != nil ||
                record.anchors.contains { $0.quote.range(
                    of: annotationQuery,
                    options: [.caseInsensitive, .diacriticInsensitive]
                ) != nil }
        }
    }

    /// Original document-order numbers remain stable while the search filters visible records.
    var annotationNumbers: [String: Int]
    {
        Dictionary(uniqueKeysWithValues: records.enumerated().map
        {
            ($0.element.id, $0.offset + 1)
        })
    }

    var annotationCountLabel: String
    {
        annotationQuery.isEmpty ? "\(records.count) \(records.count == 1 ? "annotation" : "annotations")" :
            "\(filteredRecords.count) of \(records.count) annotations"
    }

    func isExpanded(_ id: String) -> Bool
    {
        !collapsedIDs.contains(id)
    }

    func expandAll()
    {
        collapsedIDs = []
    }

    func collapseAll()
    {
        collapsedIDs = Set(records.map(\.id))
    }

    func setExpanded(_ id: String, _ value: Bool)
    {
        if value
        {
            collapsedIDs.remove(id)
        }
        else
        {
            collapsedIDs.insert(id)
        }
    }

    func selectAnnotation(_ id: String)
    {
        guard records.contains(where: {
            $0.id == id
        }) else
        {
            return
        }
        if !filteredRecords.contains(where: {
            $0.id == id
        })
        {
            annotationQuery = ""
        }
        collapsedIDs.remove(id)
        inspectorTab = "Annotations"
        selectedID = id
        revealToken = UUID()
        shown = true
    }

    func refreshNoteMatches(selectFirst: Bool)
    {
        updateNoteMatches(TextSearch.ranges(in: text, query: noteQuery))
        noteMatchIndex = -1
        if selectFirst
        {
            findNote(1)
        }
    }

    func findNote(_ direction: Int)
    {
        guard !noteMatches.isEmpty
        else
        {
            selectNoteRange(nil)
            return
        }
        if noteMatchIndex < 0
        {
            noteMatchIndex = direction < 0 ? noteMatches.count - 1 : 0
        }
        else
        {
            noteMatchIndex = (noteMatchIndex + (direction < 0 ? -1 : 1) + noteMatches.count) % noteMatches.count
        }
        selectNoteRange(noteMatches[noteMatchIndex])
    }

    var noteMatchLabel: String
    {
        noteMatches.isEmpty ? "No matches" : "\(max(0, noteMatchIndex + 1)) of \(noteMatches.count)\(noteMatches.count == 10000 ? "+" : "")"
    }
}
