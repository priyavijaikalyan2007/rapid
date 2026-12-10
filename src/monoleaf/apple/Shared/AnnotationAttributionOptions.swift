// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 795aab39-bd10-4b87-b53a-9d03c84d54c2
// COMPONENT: Explicit annotation metadata controls
// PURPOSE: Configure visible timestamps and optional entered identity labels without collecting system account data.
import SwiftUI

struct AnnotationAttributionOptions: View
{
    @ObservedObject var settings: AnnotationAttributionSettings

    var body: some View
    {
        Section("Annotation details")
        {
            Toggle("Show created and updated times", isOn: $settings.policy.showTimestamps)
            Toggle("Show recorded author/device labels", isOn: $settings.policy.showIdentity)
        }
        Section("Optional attribution")
        {
            Toggle("Record author and device labels", isOn: $settings.policy.captureIdentity)
            TextField("Author label", text: $settings.policy.author)
            TextField("Device label", text: $settings.policy.device)
            Text(
                """
                You can edit labels while recording is off. Enable recording to attach them to future annotation \
                changes.
                """
            )
            .font(.caption).foregroundStyle(.secondary)
            Text(
                "Applies to future changes. Existing attribution is kept. Exports include metadata only when selected."
            )
            .font(.caption).foregroundStyle(.secondary)
        }
    }
}
