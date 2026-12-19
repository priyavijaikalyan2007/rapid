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
    var showsTitle = true
    @State private var section = "Files"
    @FocusState private var searchFocused: Bool

    var body: some View
    {
        VStack(alignment: .leading, spacing: 12)
        {
            if showsTitle
            {
                Text("Reading Library").font(.title2).accessibilityAddTraits(.isHeader)
            }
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
            }.pickerStyle(.segmented).labelsHidden()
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
                if library.canRetry
                {
                    Button("Retry")
                    {
                        Task
                        {
                            await library.refresh()
                        }
                    }
                }
            }
            if library.loading
            {
                ProgressView().controlSize(.small)
            }
            if section == "Files"
            {
                List
                {
                    ForEach(library.files)
                    { summary in
                        Button
                        {
                            session.showReadingLibrary = false
                            session.openSavedReading(summary)
                        }
                        label: {
                            ReaderFileRow(title: summary.title, path: summary.path, summary: summary)
                        }
                        .buttonStyle(.plain).accessibilityIdentifier("reading-file-" + summary.id)
                        .contextMenu
                        {
                            Button("Copy Path")
                            {
                                session.copy(summary.path)
                            }
                        }
                    }
                    libraryFooter
                }.listStyle(.plain)
            }
            else
            {
                ScrollView
                {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 200), alignment: .top)], spacing: 12)
                    {
                        ForEach(library.workspaces)
                        { summary in
                            WorkspaceCard(
                                record: summary.record,
                                detail: detail(summary),
                                selected: DocumentPresentation.isSelected(
                                    session.root,
                                    file: summary.record.folder
                                )
                            )
                            {
                                session.showReadingLibrary = false
                                session.switchWorkspace(summary.record)
                            }
                            .contextMenu
                            {
                                Button("Copy Path")
                                {
                                    session.copy(summary.record.path)
                                }
                            }
                        }
                    }.padding(1)
                    libraryFooter
                }
            }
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

    private func detail(_ summary: WorkspaceReadingSummary) -> String
    {
        "\(summary.fileCount) \(summary.fileCount == 1 ? "file" : "files") · " +
            "\(summary.annotationCount) \(summary.annotationCount == 1 ? "annotation" : "annotations") · " +
            "\(summary.notesFileCount) with notes"
    }

    @ViewBuilder private var libraryFooter: some View
    {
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
        if library.canShowEmptyState && (section == "Files" ? library.files.isEmpty : library.workspaces.isEmpty)
        {
            Text(library.query.isEmpty ? "No saved reading data yet." : "No matching saved reading data.")
                .foregroundStyle(.secondary)
        }
    }
}
