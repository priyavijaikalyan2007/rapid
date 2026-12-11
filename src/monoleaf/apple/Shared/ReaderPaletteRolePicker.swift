// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 82f1bb61-dc06-4e83-95d3-72eed00304da
// COMPONENT: Shared reader palette control
// PURPOSE: Edit the same bounded color roles from Appearance and focused table settings.
import SwiftUI

struct ReaderPaletteRolePicker: View
{
    @ObservedObject var session: ReaderSession
    let role: PaletteRole
    let dark: Bool

    var body: some View
    {
        Picker(role.label, selection: Binding(get: {
            session.preferences.palette.choice(role: role, dark: dark)
        }, set: {
            session.preferences.palette.set(role: role, choice: $0, dark: dark)
        }))
        {
            ForEach(PaletteSwatch.allCases, id: \.rawValue)
            { swatch in
                HStack
                {
                    Circle().fill(color(swatch)).frame(width: 12, height: 12)
                    Text(swatch.label)
                }.tag(swatch.rawValue)
            }
        }
    }

    private func color(_ swatch: PaletteSwatch) -> Color
    {
        let rgb = UInt32(swatch.hex(dark: dark, surface: role.isSurface).dropFirst(), radix: 16) ?? 0
        return Color(
            .sRGB,
            red: Double((rgb >> 16) & 255) / 255,
            green: Double((rgb >> 8) & 255) / 255,
            blue: Double(rgb & 255) / 255
        )
    }
}
