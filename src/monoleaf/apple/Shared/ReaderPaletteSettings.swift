// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 03fa4ee0-77fb-41e5-ac84-9c6cc856e5b1
// COMPONENT: Native palette customization
// PURPOSE: Edit separate light and dark reader colors using named, contrast-checked swatches.
import SwiftUI

struct ReaderPaletteSettings: View
{
    @ObservedObject var session: ReaderSession
    @AppStorage("appearance-mode") private var appearance = "system"
    @Environment(\.dismiss) private var dismiss
    @State private var dark = false

    var body: some View
    {
        VStack(spacing: 0)
        {
            Form
            {
                Section("Reader colors")
                {
                    Picker("Edit palette", selection: $dark)
                    {
                        Text("Light").tag(false)
                        Text("Dark").tag(true)
                    }.pickerStyle(.segmented)
                    HStack
                    {
                        Menu("Apply Preset")
                        {
                            preset("Standard", name: "default")
                            preset("Blue / Amber", name: "blue-amber")
                            preset("Grayscale", name: "grayscale")
                            preset("High Contrast", name: "high-contrast")
                            preset("Neutral", name: "neutral")
                            preset("Ocean", name: "ocean")
                            preset("Forest", name: "forest")
                        }
                        Button(dark ? "Preview Dark" : "Preview Light")
                        {
                            appearance = dark ? "dark" : "light"
                        }
                    }
                    Toggle("Enhanced text contrast (7:1)", isOn: Binding(get: {
                        session.preferences.palette.enhancedContrast(dark: dark)
                    }, set: {
                        session.preferences.palette.setEnhancedContrast($0, dark: dark)
                    })).accessibilityIdentifier("palette-enhanced-contrast")
                    preview
                    Text("Colors save automatically for this document and as defaults for new documents.")
                        .font(.caption).foregroundStyle(.secondary)
                }
                roles("Document", values: [.readerText, .readerBackground, .linkText])
                roles("Headings", values: Array(PaletteRole.allCases.prefix(6)))
                roles("Captions, equations, and callouts", values: Array(PaletteRole.allCases[6 ... 10]))
                roles("Tables", values: PaletteRole.tableRoles)
                Section("Readability")
                {
                    Text(
                        """
                        Standard text keeps at least 4.5:1 contrast. Enhanced contrast targets 7:1 in both \
                        appearances.
                        """
                    )
                    Text(
                        """
                        Blue / Amber avoids red–green pairs. Grayscale and High Contrast do not require hue \
                        recognition.
                        """
                    )
                    Text("Links stay underlined. Headers stay bold. Enhanced highlights use outlines and underlines.")
                    Text(
                        """
                        System Increase Contrast also uses the enhanced palette. Black or white replaces \
                        low-contrast text colors.
                        """
                    )
                    Text(
                        """
                        Callout colors apply to block quotes. Author diagram colors remain unchanged. Enhanced \
                        contrast uses document ink for code tokens.
                        """
                    )
                    Text("Select Band columns instead of rows in Settings to change table banding.")
                }.font(.caption).foregroundStyle(.secondary)
            }.formStyle(.grouped)
            Divider()
            HStack
            {
                Button(dark ? "Reset Dark Palette" : "Reset Light Palette")
                {
                    session.preferences.palette.reset(dark: dark)
                }
                Spacer()
                Button("Done")
                {
                    dismiss()
                }.keyboardShortcut(.defaultAction)
            }.padding(12)
        }
        #if os(macOS)
        .frame(minWidth: 600, idealWidth: 660, minHeight: 560)
        #else
        .frame(minWidth: 300)
        #endif
    }

    private var preview: some View
    {
        let colors = session.preferences.palette.resolve(dark: dark)
        return VStack(alignment: .leading, spacing: 8)
        {
            Text("Reading preview").font(.headline).foregroundStyle(color(colors["heading1"]))
            Text("Document text and a link").foregroundStyle(color(colors["readerText"]))
            Text("Underlined link").underline().foregroundStyle(color(colors["linkText"]))
            VStack(alignment: .leading, spacing: 0)
            {
                Text("Table header").bold().padding(8).frame(maxWidth: .infinity, alignment: .leading)
                    .foregroundStyle(color(colors["tableHeaderText"]))
                    .background(color(colors["tableHeaderBackground"]))
                Text("Alternate row").padding(8).frame(maxWidth: .infinity, alignment: .leading)
                    .foregroundStyle(color(colors["tableText"]))
                    .background(color(colors["rowAlternate"]))
            }
        }.padding().frame(maxWidth: .infinity, alignment: .leading)
        .background(color(colors["readerBackground"]))
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .accessibilityElement(children: .combine)
    }

    private func color(_ hex: String?) -> Color
    {
        let value = UInt32((hex ?? "#000000").dropFirst(), radix: 16) ?? 0
        return Color(
            .sRGB,
            red: Double((value >> 16) & 255) / 255,
            green: Double((value >> 8) & 255) / 255,
            blue: Double(value & 255) / 255
        )
    }

    private func preset(_ title: String, name: String) -> some View
    {
        Button(title)
        {
            session.preferences.palette.preset(name, dark: dark)
        }
    }

    private func roles(_ title: String, values: [PaletteRole]) -> some View
    {
        Section(title)
        {
            ForEach(values, id: \.rawValue)
            { role in
                ReaderPaletteRolePicker(session: session, role: role, dark: dark)
            }
        }
    }
}
