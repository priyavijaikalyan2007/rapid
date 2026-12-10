// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 20a17a0c-793a-4811-9415-f0838e6b73a2
// COMPONENT: Remote reading controls
// PURPOSE: Keep app-wide remote loading separate from cached offline reading and document appearance.
import SwiftUI

struct RemoteContentOptions: View
{
    @ObservedObject var settings: RemoteContentSettings
    var body: some View
    {
        Section("Remote content")
        {
            Toggle("Load remote content", isOn: $settings.policy.enabled)
                .accessibilityIdentifier("remote-content-enabled")
            Toggle("Offline mode", isOn: $settings.policy.offline)
                .disabled(!settings.policy.enabled).accessibilityIdentifier("remote-content-offline")
            Text(
                """
                These settings apply to all documents. Remote loading controls URL imports, linked Markdown, and \
                remote images. Offline mode uses cached content only. Local files remain available.
                """
            )
            .font(.caption).foregroundStyle(.secondary)
        }
    }
}
