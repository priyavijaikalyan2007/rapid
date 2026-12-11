// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: dff71b0b-ad4a-43c5-8b51-e0e2417117b5
// Created: 2026
// COMPONENT: Native sidebar geometry bridge
// PURPOSE: Observe actual split panes while retaining native resize behavior.
import SwiftUI

struct SidebarWidthProbe: NSViewRepresentable
{
    let session: ReaderSession
    let leading: Bool

    func makeNSView(context: Context) -> SidebarWidthView
    {
        let view = SidebarWidthView()
        view.session = session
        view.leading = leading
        return view
    }

    func updateNSView(_ view: SidebarWidthView, context: Context)
    {
        view.session = session
        view.leading = leading
        view.scheduleRestore()
    }
}
