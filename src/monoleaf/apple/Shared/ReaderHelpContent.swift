// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: ba7c9159-f909-4a75-9ccb-c89e4a9f23ab
// COMPONENT: Shared native Help sections
// PURPOSE: Present the same reading guidance inline in Settings and in the standalone Help window.
import SwiftUI

/// The host owns scrolling, navigation and dismissal.
struct ReaderHelpContent: View
{
    var body: some View
    {
        ForEach(ReaderInformation.help)
        { topic in
            Section(topic.title)
            {
                Text(topic.detail).textSelection(.enabled)
            }
        }
        #if os(macOS)
        Section("Reading-data folder")
        {
            Text(ReadingDataDirectory.canonical(in: .applicationSupportDirectory).path)
                .font(.system(.caption, design: .monospaced)).textSelection(.enabled)
        }
        #endif
    }
}
