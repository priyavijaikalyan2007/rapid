// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: c3531fab-69d7-40d8-b040-6264d660f7a8
// COMPONENT: Native reading navigation
// PURPOSE: Browse recent workspace folders without hiding their identity in a long menu.
import SwiftUI

struct WorkspaceBrowserView: View
{
    @ObservedObject var session: ReaderSession
    @ObservedObject var library: WorkspaceLibrary
    var openFolder: () -> Void
    var dismiss: () -> Void
    @State private var query = ""

    var body: some View
    {
        VStack(alignment: .leading, spacing: 16)
        {
            HStack
            {
                Text("Workspaces").font(.title2).accessibilityAddTraits(.isHeader)
                Spacer()
                Button("Done", action: dismiss).keyboardShortcut(.cancelAction)
            }
            TextField("Search workspaces", text: $query).textFieldStyle(.roundedBorder)
            Button("Open Folder as Workspace…")
            {
                dismiss()
                openFolder()
            }
            if let error = library.error
            {
                Text(error).foregroundStyle(.red)
                Button("Retry")
                {
                    Task
                    {
                        await library.refresh()
                    }
                }
            }
            ScrollView
            {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 200), alignment: .top)], spacing: 12)
                {
                    ForEach(library.records.filter
                    {
                        query.isEmpty || $0.path.localizedStandardContains(query)
                    })
                    { record in
                        WorkspaceCard(
                            record: record,
                            selected: DocumentPresentation.isSelected(session.root, file: record.folder)
                        )
                        {
                            dismiss()
                            session.switchWorkspace(record)
                        }
                        .contextMenu
                        {
                            Button("Forget Workspace", role: .destructive)
                            {
                                Task
                                {
                                    await library.forget(record)
                                }
                            }
                        }
                    }
                }.padding(1)
                if library.records.isEmpty && library.error == nil
                {
                    ContentUnavailableView(
                        "No Workspaces",
                        systemImage: "folder",
                        description: Text("Open a folder to start a workspace.")
                    )
                }
            }
            Text("Forgetting a workspace keeps its files, annotations and notes.")
                .font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        }
        .padding(20).frame(idealWidth: 600, idealHeight: 480)
        .task
        {
            await library.refresh()
        }
    }
}
