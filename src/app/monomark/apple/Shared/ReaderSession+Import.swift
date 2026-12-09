// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: e79c89dc-84cb-4836-a8c8-1d588532d207
// COMPONENT: User-requested remote Markdown import
// PURPOSE: Load a bounded local copy without replacing reading data on a failed download.
import Foundation

extension ReaderSession
{
    func beginRemoteImport(_ input: String)
    {
        cancelRemoteImport()
        let ticket = remoteImportGeneration
        isLoading = true
        message = "Downloading Markdown…"
        remoteImportTask = Task
        {
            do
            {
                let file = try await RemoteMarkdownLoader().load(input, cache: importDirectory)
                guard ticket == remoteImportGeneration, !Task.isCancelled
                else
                {
                    return
                }
                remoteImportTask = nil
                if url != nil, let openNewTab
                {
                    isLoading = false
                    message = "Downloaded Markdown opened in a new tab."
                    openNewTab(file, nil, nil)
                }
                else
                {
                    open(file)
                }
            }
            catch
            {
                guard ticket == remoteImportGeneration, !Task.isCancelled
                else
                {
                    return
                }
                remoteImportTask = nil
                message = error.localizedDescription
                isLoading = false
            }
        }
    }

    func cancelRemoteImport()
    {
        remoteImportTask?.cancel()
        remoteImportTask = nil
        remoteImportGeneration = UUID()
    }
}
