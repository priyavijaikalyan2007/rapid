// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: a57a19c4-54f1-40e4-91d0-a109307e72c7
// Created: 2026
// COMPONENT: Sidebar restoration controls
// PURPOSE: Expose the app-wide option while retaining native pane controls.
import SwiftUI

struct SidebarRestorationOptions: View
{
    @ObservedObject var settings: SidebarLayoutSettings

    var body: some View
    {
        Section("Sidebars")
        {
            Toggle("Remember Sidebar Layout", isOn: $settings.rememberLayout)
                .accessibilityIdentifier("remember-sidebar-layout")
            Text(
                """
                Restore open or closed panes, selected tabs and preferred widths for each workspace or standalone \
                file.
                """
            )
            .font(.caption).foregroundStyle(.secondary)
            Text(
                """
                Smaller windows use a temporary layout without replacing preferred widths. On iPhone, navigation \
                stays a sheet.
                """
            )
            .font(.caption).foregroundStyle(.secondary)
        }
    }
}
