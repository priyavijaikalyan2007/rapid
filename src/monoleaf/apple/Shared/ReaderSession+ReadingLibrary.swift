// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 1cce1937-ee94-402f-9721-ed0c2df08cb6
// COMPONENT: Saved-reading navigation
// PURPOSE: Reuse history bookmarks and known workspace grants when opening a library entry.
import Foundation

extension ReaderSession
{
    func openSavedReading(_ summary: ReadingDataSummary)
    {
        Task
        {
            do
            {
                if let saved = try await Task.detached(operation: { [store] in
                    try store?.state(id: summary.id, path: summary.path)
                }).value
                {
                    reopen(saved)
                }
                else if let workspace = try await workspaces.containing(path: summary.path)
                {
                    let folder = resolve(workspace.bookmark) ?? workspace.folder
                    open(URL(fileURLWithPath: summary.path), folder: folder)
                }
                else
                {
                    open(URL(fileURLWithPath: summary.path))
                }
            }
            catch
            {
                fail(error)
            }
        }
    }
}
