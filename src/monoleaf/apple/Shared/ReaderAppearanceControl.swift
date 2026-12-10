// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: a749b078-073f-4205-9f10-3c2244385044
// COMPONENT: Direct reader appearance control
// PURPOSE: Switch light/dark immediately while retaining native menu access to system appearance.
import SwiftUI

struct ReaderAppearanceControl: View
{
    @AppStorage("appearance-mode") private var appearance = "system"
    @Environment(\.colorScheme) private var colorScheme

    private var dark: Bool
    {
        appearance == "dark" || (appearance != "light" && colorScheme == .dark)
    }

    private var title: String
    {
        dark ? "Switch to Light Mode" : "Switch to Dark Mode"
    }

    var body: some View
    {
        Menu
        {
            Picker("Appearance", selection: $appearance)
            {
                Text("System").tag("system")
                Text("Light").tag("light")
                Text("Dark").tag("dark")
            }.pickerStyle(.inline)
        }
        label:
        {
            Label(title, systemImage: dark ? "sun.max" : "moon")
        }
        primaryAction:
        {
            appearance = dark ? "light" : "dark"
        }
        .labelStyle(.iconOnly)
        .accessibilityIdentifier("reader-appearance-toggle")
        .accessibilityLabel(title)
        .accessibilityValue(appearance.capitalized)
        .accessibilityHint("Open the menu for System, Light, or Dark.")
        .help(title + ". Open the menu for System, Light or Dark.")
    }
}
