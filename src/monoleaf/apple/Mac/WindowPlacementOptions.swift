// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: 21072ca6-f5d4-4cb4-a9d5-9bc28b838f42
// Created: 2026
// COMPONENT: Native Mac window settings
// PURPOSE: Expose independent app-wide window restoration controls.
import SwiftUI

struct WindowPlacementOptions: View
{
    @ObservedObject var settings: WindowPlacementSettings

    var body: some View
    {
        Section("Window")
        {
            Toggle("Restore Last Window Position", isOn: $settings.restorePosition)
                .accessibilityIdentifier("restore-window-position")
            Toggle("Restore Last Window Size", isOn: $settings.restoreSize)
                .accessibilityIdentifier("restore-window-size")
            Text("Applies to new windows and the next launch. These choices apply across documents.")
                .font(.caption).foregroundStyle(.secondary)
            Text("With both off, windows open maximized on the main display. Size only centers the saved size.")
                .font(.caption).foregroundStyle(.secondary)
            Text("Position only opens maximized on the remembered display. Both on restore size and position.")
                .font(.caption).foregroundStyle(.secondary)
        }
    }
}
