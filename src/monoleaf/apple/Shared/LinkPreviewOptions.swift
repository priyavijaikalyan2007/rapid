// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: f8bc0efc-102e-46f2-aaa2-c3b055d94faf
// COMPONENT: Local Markdown previews
// PURPOSE: Render bounded local content and preserve preferred preview dimensions.
import SwiftUI

struct LinkPreviewOptions: View
{
    @ObservedObject var settings: LinkPreviewSettings

    var body: some View
    {
        Section("Link previews")
        {
            Stepper(
                "Default width: \(Int(settings.preferences.width)) points",
                value: $settings.preferences.width,
                in: 240 ... 1200,
                step: 20
            )
            .accessibilityIdentifier("preview-default-width")
            Stepper(
                "Default height: \(Int(settings.preferences.height)) points",
                value: $settings.preferences.height,
                in: 180 ... 1000,
                step: 20
            )
            .accessibilityIdentifier("preview-default-height")
            Toggle("Remember last preview size", isOn: $settings.preferences.rememberLastSize)
                .accessibilityIdentifier("preview-remember-size")
            Button("Use Default Preview Size")
            {
                settings.resetSize()
            }
            Text(
                """
                Drag the preview's corner to resize. Focus the resize control and use arrow keys for keyboard \
                resizing.
                """
            )
            .font(.caption).foregroundStyle(.secondary)
            Text(
                """
                Previews show a bounded Markdown preamble. Smaller screens temporarily fit the box without \
                changing its saved size.
                """
            )
            .font(.caption).foregroundStyle(.secondary)
        }
    }
}
