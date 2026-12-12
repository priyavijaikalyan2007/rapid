// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: ef7f7364-5404-4f3a-834e-ae8912f36032
// COMPONENT: Reader document bookmarks
// PURPOSE: Resolve native document grants without inferring authority from stored paths.
import Foundation

extension ReaderSession
{
    func bookmark(_ url: URL) -> Data?
    {
        #if os(macOS)
        try? url.bookmarkData(
            options: [.withSecurityScope, .securityScopeAllowOnlyReadAccess],
            includingResourceValuesForKeys: nil,
            relativeTo: nil
        )
        #else
        try? url.bookmarkData(options: .minimalBookmark, includingResourceValuesForKeys: nil, relativeTo: nil)
        #endif
    }

    /// Retain write access only after an explicit current-file export succeeds.
    func writableBookmark(_ url: URL) -> Data?
    {
        #if os(macOS)
        try? url.bookmarkData(options: .withSecurityScope, includingResourceValuesForKeys: nil, relativeTo: nil)
        #else
        try? url.bookmarkData(options: .minimalBookmark, includingResourceValuesForKeys: nil, relativeTo: nil)
        #endif
    }

    func exportURL(source: URL, destination: URL) -> URL
    {
        let canonical = source.resolvingSymlinksInPath().standardizedFileURL
        guard destination.resolvingSymlinksInPath().standardizedFileURL == canonical,
              url?.resolvingSymlinksInPath().standardizedFileURL == canonical
        else
        {
            return destination
        }
        let stored = state.flatMap
        {
            try? store?.state(id: $0.id, path: $0.path)
        }
        let latest = ReadingState.latestForRestore(snapshot: state, stored: stored)
        // Another tab can approve export after this tab loads. Reuse only saved file-write grants.
        for data in [latest?.writeBookmark, state?.writeBookmark, stored?.writeBookmark].compactMap({
            $0
        })
        {
            if let granted = resolve(data), granted.resolvingSymlinksInPath().standardizedFileURL == canonical
            {
                return granted
            }
        }
        return destination
    }

    func resolve(_ data: Data?) -> URL?
    {
        guard let data
        else
        {
            return nil
        }
        var stale = false
        #if os(macOS)
        return try? URL(
            resolvingBookmarkData: data,
            options: .withSecurityScope,
            relativeTo: nil,
            bookmarkDataIsStale: &stale
        )
        #else
        return try? URL(resolvingBookmarkData: data, relativeTo: nil, bookmarkDataIsStale: &stale)
        #endif
    }
}
