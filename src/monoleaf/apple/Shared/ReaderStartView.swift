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
        VStack(alignment: .leading, spacing: 16)
        {
            HStack
            {
                VStack(alignment: .leading)
                {
                    Text("Monoleaf").font(.largeTitle)
                    Text("Start").font(.title2).foregroundStyle(.secondary).accessibilityIdentifier("reader-start-page")
                }
                Spacer()
                ViewThatFits
                {
                    HStack
                    {
                        openingButtons
                    }
                    VStack(alignment: .trailing)
                    {
                        openingButtons
                    }
                }
            }
            Picker("Start", selection: $section)
            {
                Text("Recent").tag("Recent")
                Text("Reading Library").tag("Reading Library")
            }.pickerStyle(.segmented)
            if section == "Reading Library"
            {
                ReadingLibraryView(session: session, library: session.library)
            }
            else
            {
                recent
            }
        }.padding().frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .task
        { session.refreshHistory()
            await workspaces.refresh()
        }
    }

    private var openingButtons: some View
    {
        Group
        {
            Button("Open File", action: openFile)
            Button("Open Folder", action: openFolder)
        }
    }

    private var recent: some View
    {
        VStack(alignment: .leading)
        {
            TextField("Search recent files", text: $session.historyQuery).textFieldStyle(.roundedBorder)
                .onChange(of: session.historyQuery)
                { _, _ in
                    session.refreshHistory()
                }
            List
            {
                Section("Recent workspaces")
                {
                    ForEach(workspaces.records)
                    { record in
                        Button
                        {
                            session.switchWorkspace(record)
                        }
                        label: { Label(record.title, systemImage: "folder")
                            Text(record.path).font(.caption).foregroundStyle(.secondary)
                        }
                    }
                    if workspaces.records
                        .isEmpty
                    {
                        Text("Open a folder to start a workspace.").foregroundStyle(.secondary)
                    }
                }
                Section("Recent files")
                {
                    ForEach(session.history)
                    { record in
                        Button
                        {
                            session.reopen(record)
                        }
                        label:
                        {
                            VStack(alignment: .leading)
                            {
                                Text(record.title)
                                Text(record.path).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                            }.frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle())
                        }.buttonStyle(.plain)
                    }
                    if session.history.count > 0 && session.history.count % 100 == 0
                    {
                        Button("Load More Files")
                        {
                            session.refreshHistory(append: true)
                        }
                    }
                    if session.history
                        .isEmpty
                    {
                        Text("Open a Markdown file to start reading.").foregroundStyle(.secondary)
                    }
                }
            }.listStyle(.plain)
        }
    }
}
