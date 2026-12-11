// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 2f3c64c2-f506-4d01-bb0b-753dc26718d8
// COMPONENT: Persistent reading history
// PURPOSE: Checkpoint positions and recover granted files through bounded history pages.
import Foundation

extension ReaderSession
{
    func checkpoint()
    {
        guard var saved = state, !forgotten, let store
        else
        {
            return
        }
        saved.preferences = preferences
        saved.sidebarLayout = rememberedSidebarLayout
        saved.updatedAt = Date().timeIntervalSince1970
        state = saved
        Task
        {
            do
            {
                try await Task.detached(priority: .utility)
                {
                    try store.record(saved)
                }.value
                if section == "History"
                {
                    refreshHistory()
                }
            }
            catch
            {
                fail(ReaderFailure.invalidStore)
            }
        }
    }

    func refreshHistory(append: Bool = false)
    {
        guard let store
        else
        {
            return
        }
        let query = historyQuery
        let offset = append ? history.count : 0
        Task
        {
            do
            {
                let page = try await Task.detached
                {
                    try store.page(query: query, offset: offset, limit: 100)
                }.value
                guard query == historyQuery
                else
                {
                    return
                }
                if append
                {
                    history += page
                }
                else
                {
                    history = page
                }
            }
            catch
            {
                fail(error)
            }
        }
    }

    func reopen(_ record: ReadingState)
    {
        let file = resolve(record.bookmark) ?? URL(fileURLWithPath: record.path)
        let folder = resolve(record.rootBookmark) ?? record.rootPath.map
        {
            URL(fileURLWithPath: $0)
        }
        open(file, folder: folder, resume: record)
    }

    func forget(_ record: ReadingState)
    {
        if state?.id == record.id
        {
            forgotten = true
        }
        do
        {
            try store?.forget(record.id)
            refreshHistory()
        }
        catch
        {
            fail(error)
        }
    }

    func clearHistory()
    {
        forgotten = true
        do
        {
            try store?.clear()
            refreshHistory()
        }
        catch
        {
            fail(error)
        }
    }
}
