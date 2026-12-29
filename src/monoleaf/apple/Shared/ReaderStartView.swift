// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 9695b9bd-967b-4375-ab5d-03594885fe8f
// COMPONENT: Native reader start page
// PURPOSE: Make recent workspaces, complete file history and saved reading data accessible without closing document tabs.
import SwiftUI

struct ReaderStartView: View
{
    @ObservedObject var session: ReaderSession
    @ObservedObject var workspaces: WorkspaceLibrary
    var openFile: () -> Void
    var openFolder: () -> Void
    @State private var section = "Recent"

    var body: some View
    {
        VStack(alignment: .leading, spacing: 20)
        {
            ViewThatFits(in: .horizontal)
            {
                HStack(spacing: 24)
                {
                    identity
                    Spacer(minLength: 16)
                    openingButtons
                }
                VStack(alignment: .leading, spacing: 16)
                {
                    identity
                    openingButtons
                }
            }
            Picker("Start", selection: $section)
            {
                Text("Recent").tag("Recent")
                Text("Reading Library").tag("Reading Library")
            }.pickerStyle(.segmented).labelsHidden()
            if section == "Reading Library"
            {
                ReadingLibraryView(session: session, library: session.library, showsTitle: false)
            }
            else
            {
                recent
            }
        }
        .padding(24).frame(maxWidth: 1060)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .task
        {
            session.refreshHistory()
            await workspaces.refresh()
        }
    }

    private var identity: some View
    {
        HStack(spacing: 14)
        {
            Image("MonoleafBrand").resizable().scaledToFit().frame(width: 56, height: 56).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2)
            {
                Text("Monoleaf").font(.title.weight(.semibold))
                Text("Start").font(.subheadline).foregroundStyle(.secondary)
                    .accessibilityIdentifier("reader-start-page")
            }
        }.fixedSize(horizontal: true, vertical: false)
    }

    private var openingButtons: some View
    {
        HStack(spacing: 12)
        {
            Button(action: openFile)
            {
                Label("Open File", systemImage: "doc.badge.plus")
            }
            Button(action: openFolder)
            {
                Label("Open Folder", systemImage: "folder.badge.plus")
            }
        }.buttonStyle(.bordered).controlSize(.large)
    }

    private var recent: some View
    {
        VStack(alignment: .leading, spacing: 12)
        {
            TextField("Search recent files", text: $session.historyQuery).textFieldStyle(.roundedBorder)
                .onChange(of: session.historyQuery)
                { _, _ in
                    session.refreshHistory()
                }
            ScrollView
            {
                LazyVStack(alignment: .leading, spacing: 16)
                {
                    Text("Recent workspaces").font(.headline).accessibilityAddTraits(.isHeader)
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 200), alignment: .top)], spacing: 12)
                    {
                        ForEach(workspaces.records)
                        { record in
                            WorkspaceCard(
                                record: record,
                                selected: DocumentPresentation.isSelected(session.root, file: record.folder)
                            )
                            {
                                session.switchWorkspace(record)
                            }
                            .contextMenu
                            {
                                Button("Forget Workspace", role: .destructive)
                                {
                                    Task
                                    {
                                        await workspaces.forget(record)
                                    }
                                }
                                Button("Copy Path")
                                {
                                    session.copy(record.path)
                                }
                            }
                        }
                    }.padding(.vertical, 4)
                    if let error = workspaces.error
                    {
                        Text(error).foregroundStyle(.red)
                    }
                    else if workspaces.records.isEmpty
                    {
                        Text("Open a folder to start a workspace.").foregroundStyle(.secondary)
                    }
                    Text("Recent files").font(.headline).accessibilityAddTraits(.isHeader)
                    ForEach(session.history)
                    { record in
                        Button
                        {
                            session.reopen(record)
                        }
                        label: {
                            ReaderFileRow(title: record.title, path: record.path)
                        }
                        .buttonStyle(.plain)
                        .contextMenu
                        {
                            Button("Copy Path")
                            {
                                session.copy(record.path)
                            }
                        }
                        Divider()
                    }
                    if session.history.count > 0 && session.history.count % 100 == 0
                    {
                        Button("Load More Files")
                        {
                            session.refreshHistory(append: true)
                        }
                    }
                    if session.history.isEmpty
                    {
                        Text("Open a Markdown file to start reading.").foregroundStyle(.secondary)
                    }
                }
            }
        }
    }
}
