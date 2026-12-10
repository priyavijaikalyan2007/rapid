// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 94900642-4a7e-490a-9003-c6c81c55462e
// COMPONENT: Focused table appearance settings
// PURPOSE: Configure semantic regions, independent borders and adaptive color pairs.
import SwiftUI

extension ReaderSettings
{
    @ViewBuilder var tablesSection: some View
    {
        tableRegionsSection
        tableBordersSection
        tablePaletteSection
    }

    private var tableRegionsSection: some View
    {
        Section("Table regions")
        {
            Toggle("Style header row", isOn: $session.preferences.tableAppearance.headerRow)
                .help("Choose its text and background colors under Table colors > Header row.")
            Toggle("Band columns instead of rows", isOn: $session.preferences.columnBanding)
            Toggle("Style the final row as a footer", isOn: $session.preferences.tableAppearance.footerRow)
            Toggle("Emphasize first column", isOn: $session.preferences.tableAppearance.firstColumn)
            Toggle("Emphasize last column", isOn: $session.preferences.tableAppearance.lastColumn)
            Text("Markdown does not identify footer rows. Enable footer styling only when the final row is a summary.")
                .font(.caption).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var tableBordersSection: some View
    {
        Section("Table borders")
        {
            Toggle("Interior borders", isOn: $session.preferences.tableAppearance.innerBorders)
            Toggle("Exterior border", isOn: $session.preferences.tableAppearance.outerBorders)
            Stepper(
                "Border width: \(session.preferences.tableAppearance.borderWidth.formatted()) px",
                value: $session.preferences.tableAppearance.borderWidth,
                in: 0 ... 6,
                step: 0.5
            )
            ReaderPaletteRolePicker(session: session, role: .tableBorder, dark: tablePaletteDark)
        }
    }

    private var tablePaletteSection: some View
    {
        Section("Table colors")
        {
            Picker("Edit palette", selection: $tablePaletteDark)
            {
                Text("Light").tag(false)
                Text("Dark").tag(true)
            }.pickerStyle(.segmented)
            tableColors("Header row", roles: [.tableHeaderText, .tableHeaderBackground])
            tableColors("Footer", roles: [.tableFooterText, .tableFooterBackground])
            tableColors("First column", roles: [.firstColumnText, .firstColumnBackground])
            tableColors("Last column", roles: [.lastColumnText, .lastColumnBackground])
            tableColors("Body and bands", roles: [.tableText, .tableBackground, .rowAlternate, .columnAlternate])
            Text(
                "Text colors keep at least 4.5:1 contrast. Header and footer colors take precedence over column colors."
            )
            .font(.caption).foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityIdentifier("table-contrast-guidance")
        }
    }

    private func tableColors(_ title: String, roles: [PaletteRole]) -> some View
    {
        DisclosureGroup(title)
        {
            ForEach(roles, id: \.rawValue)
            {
                ReaderPaletteRolePicker(session: session, role: $0, dark: tablePaletteDark)
            }
        }
    }
}
