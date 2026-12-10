// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: e9db7cef-c3b0-40c0-bcff-88adf3807706
// COMPONENT: Native workspace switcher
// PURPOSE: Expose recent folder workspaces without replacing document tabs or reading history.
import SwiftUI

struct WorkspaceMenu: View
{
    @ObservedObject var session: ReaderSession
    var openFolder: () -> Void
    @State private var showing = false

    var body: some View
    {
        Button
        {
            showing = true
        }
        label:
        {
            HStack
            {
                Label(title, systemImage: "folder")
                Spacer(minLength: 4)
                Image(systemName: "chevron.down").imageScale(.small).accessibilityHidden(true)
            }.lineLimit(1).frame(maxWidth: .infinity, alignment: .leading)
        }
        .help("Browse and switch workspaces. Other document tabs stay open.")
        .accessibilityLabel("Workspace: " + title)
        .popover(isPresented: $showing)
        {
            WorkspaceBrowserView(session: session, library: session.workspaces, openFolder: openFolder)
            {
                showing = false
            }
        }
    }

    private var title: String
    {
        if let root = session.root, root != session.url
        {
            return root.lastPathComponent
        }
        return "Workspaces"
    }
}
