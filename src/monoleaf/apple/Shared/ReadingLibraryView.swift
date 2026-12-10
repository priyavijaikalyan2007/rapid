// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: e1cfd16c-338d-40c4-aaae-da0bbd9b989c
// COMPONENT: Native saved-reading library
// PURPOSE: Search and page every file and known workspace that contains app-local notes or annotations.
import SwiftUI

struct ReadingLibraryView: View
{
    @ObservedObject var session: ReaderSession
    @ObservedObject var library: ReadingLibrary
    @State private var section = "Files"
    @FocusState private var searchFocused: Bool

    var body: some View
    {
        VStack(alignment: .leading, spacing: 12)
        {
            Text("Reading Library").font(.title2).accessibilityAddTraits(.isHeader)
            Text("Files and workspaces with saved annotations or notes on this device.")
                .font(.callout).foregroundStyle(.secondary)
            TextField("Search files or workspaces", text: $library.query).textFieldStyle(.roundedBorder)
                .accessibilityIdentifier("reading-library-search")
                .focused($searchFocused)
                .onSubmit
                {
                    searchFocused = false
                }
            Picker("Library", selection: $section)
            {
                Text("Files").tag("Files")
                Text("Workspaces").tag("Workspaces")
            }.pickerStyle(.segmented)
            if section == "Files"
            {
                Picker("Saved data", selection: $library.filter)
                {
                    ForEach(ReadingDataFilter.allCases)
                    {
                        Text($0.rawValue).tag($0)
                    }
                }
            }
            if let error = library.error
            {
                Text(error).foregroundStyle(.red).textSelection(.enabled)
                Button("Retry")
                {
                    Task
                    {
                        await library.refresh()
                    }
                }
            }
            if library.loading
            {
                ProgressView().controlSize(.small)
            }
            List
            {
                if section == "Files"
                {
                    ForEach(library.files)
                    { summary in
                        Button
                        { session.showReadingLibrary = false
                            session.openSavedReading(summary)
                        }
                        label:
                        {
                            VStack(alignment: .leading, spacing: 4)
                            {
                                HStack
                                { Text(summary.title)
                                    Spacer()
                                    ReadingDataBadges(summary: summary)
                                }
                                Text(summary.path).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                            }.frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle())
                        }.buttonStyle(.plain).accessibilityIdentifier("reading-file-" + summary.id)
                    }
                }
                else
                {
                    ForEach(library.workspaces)
                    { summary in
                        Button
                        { session.showReadingLibrary = false
                            session.switchWorkspace(summary.record)
                        }
                        label:
                        {
                            VStack(alignment: .leading, spacing: 4)
                            {
                                Label(summary.record.title, systemImage: "folder")
                                Text(summary.record.path).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                                Text(
                                    """
                                    \(summary.fileCount) files · \(summary.annotationCount) annotations · \
                                    \(summary.notesFileCount) with notes
                                    """
                                )
                                .font(.caption).foregroundStyle(.secondary)
                            }.frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle())
                        }.buttonStyle(.plain)
                    }
                }
                if section == "Files" ? library.moreFiles : library.moreWorkspaces
                {
                    Button("Load More")
                    {
                        Task
                        {
                            await library.refresh(append: true)
                        }
                    }.disabled(library.loading)
                }
                if !library.loading && (section == "Files" ? library.files.isEmpty : library.workspaces.isEmpty)
                {
                    Text(library.query.isEmpty ? "No saved reading data yet." : "No matching saved reading data.")
                        .foregroundStyle(.secondary)
                }
            }.listStyle(.plain)
        }
        .onDisappear
        {
            library.deactivate()
        }
        .task(id: library.query + library.filter.rawValue)
        {
            do
            {
                try await Task.sleep(for: .milliseconds(150))
                try Task.checkCancellation()
            }
            catch
            {
                return
            }
            await library.refresh()
        }
    }
}
