// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: ebc82a9f-490f-4270-9081-6cc510f92044
// COMPONENT: Bounded saved-reading queries
// PURPOSE: Page indexed local metadata and batch visible-path badges without opening Markdown.
import Foundation

extension AnnotationStore
{
    static let dataChanged = Notification.Name("MonoleafSavedReadingDataChanged")

    func summaries(
        query: String = "", filter: ReadingDataFilter = .all, limit: Int = 100, offset: Int = 0
    ) throws -> [ReadingDataSummary]
    {
        let condition: String
        switch filter
        {
        case .all: condition = "(d.notes<>'' OR EXISTS(SELECT 1 FROM annotations a WHERE a.document_id=d.id))"
        case .annotations: condition = "EXISTS(SELECT 1 FROM annotations a WHERE a.document_id=d.id)"
        case .notes: condition = "d.notes<>''"
        }
        return try database.execute("""
            SELECT d.id,d.path,(SELECT COUNT(*) FROM annotations a WHERE a.document_id=d.id),d.notes<>''
            FROM documents d WHERE \(condition) AND instr(lower(d.path),lower(?))>0
            ORDER BY d.path COLLATE NOCASE,d.id LIMIT ? OFFSET ?
            """, [String(query.prefix(1024)), String(min(200, max(1, limit))), String(max(0, offset))]).map(summary)
    }

    func summaries(paths: [String]) throws -> [ReadingDataSummary]
    {
        var result: [ReadingDataSummary] = []
        let paths = Array(Set(paths.map
            {
                URL(fileURLWithPath: $0).standardizedFileURL.path
            }))
        for start in stride(from: 0, to: paths.count, by: 200)
        {
            let batch = Array(paths[start ..< min(paths.count, start + 200)])
            let placeholders = Array(repeating: "?", count: batch.count).joined(separator: ",")
            result += try database.execute("""
                SELECT d.id,d.path,(SELECT COUNT(*) FROM annotations a WHERE a.document_id=d.id),d.notes<>''
                FROM documents d WHERE d.path IN (\(placeholders)) AND
                (d.notes<>'' OR EXISTS(SELECT 1 FROM annotations a WHERE a.document_id=d.id))
                """, batch).map(summary)
        }
        return result
    }

    func workspaceSummaries(_ records: [WorkspaceRecord]) throws -> [WorkspaceReadingSummary]
    {
        guard !records.isEmpty
        else
        {
            return []
        }
        var results: [WorkspaceReadingSummary] = []
        for start in stride(from: 0, to: records.count, by: 100)
        {
            let batch = Array(records[start ..< min(records.count, start + 100)])
            let placeholders = Array(repeating: "(?)", count: batch.count).joined(separator: ",")
            let prefixes = batch.map
            {
                $0.path == "/" ? "/" : $0.path + "/"
            }
            let rows = try database.execute("""
                WITH roots(prefix) AS (VALUES \(placeholders)), saved AS (
                  SELECT d.path,d.notes<>'' AS has_notes,
                    (SELECT COUNT(*) FROM annotations a WHERE a.document_id=d.id) AS marks FROM documents d)
                SELECT roots.prefix,COUNT(*),SUM(saved.marks),SUM(saved.has_notes) FROM roots JOIN saved
                  ON substr(saved.path,1,length(roots.prefix))=roots.prefix
                WHERE saved.has_notes OR saved.marks>0 GROUP BY roots.prefix
                """, prefixes)
            let byPrefix = Dictionary(uniqueKeysWithValues: rows.map
            {
                ($0[0], $0)
            })
            for (record, prefix) in zip(batch, prefixes)
            {
                guard let row = byPrefix[prefix]
                else
                {
                    continue
                }
                results.append(WorkspaceReadingSummary(
                    record: record,
                    fileCount: Int(row[1]) ?? 0,
                    annotationCount: Int(row[2]) ?? 0,
                    notesFileCount: Int(row[3]) ?? 0
                ))
            }
        }
        return results
    }

    private func summary(_ row: [String]) -> ReadingDataSummary
    {
        ReadingDataSummary(id: row[0], path: row[1], annotationCount: Int(row[2]) ?? 0, hasNotes: row[3] == "1")
    }

    func notifyDataChanged()
    {
        NotificationCenter.default.post(name: Self.dataChanged, object: storagePath)
    }
}
