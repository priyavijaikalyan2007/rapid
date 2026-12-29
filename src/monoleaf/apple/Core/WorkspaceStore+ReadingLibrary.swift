// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 7e92b561-7eab-416a-bf9f-602eef1f8e8a
// COMPONENT: Saved workspace discovery
// PURPOSE: Scan bounded workspace pages and return only roots that contain saved reading data.
import Foundation

extension WorkspaceStore
{
    func readingPage(
        using annotations: AnnotationStore, query: String = "", offset: Int = 0, limit: Int = 100
    ) async throws -> WorkspaceReadingPage
    {
        let requested = min(100, max(1, limit))
        var cursor = max(0, offset)
        var result: [WorkspaceReadingSummary] = []
        while result.count < requested
        {
            try Task.checkCancellation()
            let batch = try database.execute(
                """
                SELECT payload FROM workspaces WHERE instr(lower(id),lower(?))>0 ORDER BY accessed DESC,id LIMIT ? \
                OFFSET ?
                """,
                [String(query.prefix(1024)), "100", String(cursor)]
            ).map
            {
                decode($0[0])
            }
            guard !batch.isEmpty
            else
            {
                return WorkspaceReadingPage(records: result, nextOffset: nil)
            }
            // Keep the original row offsets even when a saved folder cannot be decoded.
            let summaries = try await annotations.workspaceSummaries(batch.compactMap
            {
                $0
            })
            let matched = Dictionary(
                summaries.map
                {
                    ($0.id, $0)
                },
                uniquingKeysWith: { first, _ in
                    first
                }
            )
            for record in batch
            {
                cursor += 1
                if let record, let summary = matched[record.id]
                {
                    result.append(summary)
                }
                if result.count == requested
                {
                    return WorkspaceReadingPage(records: result, nextOffset: cursor)
                }
            }
        }
        return WorkspaceReadingPage(records: result, nextOffset: cursor)
    }
}
