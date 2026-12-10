// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: bb22729c-7765-4bf5-b4bb-5407a8f32aa4
// COMPONENT: Persisted reader palette
// PURPOSE: Keep separate adaptive choices and enforce readable text on every selected surface.
import Foundation

struct ReaderPalette: Codable, Equatable, Sendable
{
    var light: [String: String] = [:]
    var dark: [String: String] = [:]
    var lightEnhancedContrast = false
    var darkEnhancedContrast = false

    init()
    {
    }

    private enum CodingKeys: String, CodingKey
    {
        case light, dark, lightEnhancedContrast, darkEnhancedContrast
    }

    init(from decoder: Decoder) throws
    {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        light = try values.decodeIfPresent([String: String].self, forKey: .light) ?? [:]
        dark = try values.decodeIfPresent([String: String].self, forKey: .dark) ?? [:]
        lightEnhancedContrast = try values.decodeIfPresent(Bool.self, forKey: .lightEnhancedContrast) ?? false
        darkEnhancedContrast = try values.decodeIfPresent(Bool.self, forKey: .darkEnhancedContrast) ?? false
        normalize()
    }

    func enhancedContrast(dark: Bool) -> Bool
    {
        dark ? darkEnhancedContrast : lightEnhancedContrast
    }

    mutating func setEnhancedContrast(_ enabled: Bool, dark: Bool)
    {
        if dark
        {
            darkEnhancedContrast = enabled
        }
        else
        {
            lightEnhancedContrast = enabled
        }
    }

    mutating func normalize()
    {
        light = light.filter
        {
            PaletteRole(rawValue: $0.key) != nil && PaletteSwatch(rawValue: $0.value) != nil
        }
        dark = dark.filter
        {
            PaletteRole(rawValue: $0.key) != nil && PaletteSwatch(rawValue: $0.value) != nil
        }
    }

    func choice(role: PaletteRole, dark isDark: Bool) -> String
    {
        let value = (isDark ? dark : light)[role.rawValue] ?? ""
        return PaletteSwatch(rawValue: value)?.rawValue ?? role.defaultChoice.rawValue
    }

    mutating func set(role: PaletteRole, choice: String, dark isDark: Bool)
    {
        guard PaletteSwatch(rawValue: choice) != nil
        else
        {
            return
        }
        if isDark
        {
            dark[role.rawValue] = choice
        }
        else
        {
            light[role.rawValue] = choice
        }
    }

    mutating func reset(dark isDark: Bool)
    {
        setEnhancedContrast(false, dark: isDark)
        if isDark
        {
            dark = [:]
        }
        else
        {
            light = [:]
        }
    }

    mutating func preset(_ name: String, dark: Bool)
    {
        reset(dark: dark)
        if ["blue-amber", "grayscale", "high-contrast"].contains(name)
        {
            accessiblePreset(name, dark: dark)
            return
        }
        let swatch: String
        switch name
        {
        case "forest": swatch = "green"
        case "ocean": swatch = "blue"
        case "neutral": swatch = "neutral"
        default: return
        }
        for role in PaletteRole.allCases where !role.isSurface && role != .tableText && role != .readerText
        {
            set(role: role, choice: swatch, dark: dark)
        }
    }

    private mutating func accessiblePreset(_ name: String, dark: Bool)
    {
        setEnhancedContrast(true, dark: dark)
        for role in PaletteRole.allCases
        {
            let choice = name == "grayscale" && !role.isSurface ? "monochrome" : "blackWhite"
            set(role: role, choice: choice, dark: dark)
        }
        for role in [PaletteRole.rowAlternate, .columnAlternate, .tableHeaderBackground, .tableFooterBackground]
        {
            set(role: role, choice: "monochrome", dark: dark)
        }
        guard name == "blue-amber"
        else
        {
            return
        }
        for role in [
            PaletteRole.heading1,
            .heading3,
            .heading5,
            .linkText,
            .tableHeaderBackground,
            .firstColumnBackground
        ]
        {
            set(role: role, choice: "blue", dark: dark)
        }
        for role in [PaletteRole.heading2, .heading4, .heading6, .tableFooterBackground, .lastColumnBackground]
        {
            set(role: role, choice: "orange", dark: dark)
        }
    }

    func resolve(dark: Bool, increasedContrast: Bool = false) -> [String: String]
    {
        var result = Dictionary(uniqueKeysWithValues: PaletteRole.allCases.map
        {
            let swatch = PaletteSwatch(rawValue: choice(role: $0, dark: dark)) ?? $0.defaultChoice
            return ($0.rawValue, swatch.hex(dark: dark, surface: $0.isSurface))
        })
        let minimum = increasedContrast || enhancedContrast(dark: dark) ? 7.0 : 4.5
        for role in PaletteRole.allCases where !role.isSurface
        {
            let color = result[role.rawValue] ?? ""
            if backgrounds(role: role, values: result)
                .contains(where: {
                    PaletteContrast.ratio(color, $0) < minimum
                })
            {
                result[role.rawValue] = dark ? "#ffffff" : "#000000"
            }
        }
        return result
    }

    private func backgrounds(role: PaletteRole, values: [String: String]) -> [String]
    {
        if role == .tableBorder
        {
            return PaletteRole.tableRoles.filter(\.isSurface).compactMap
            {
                values[$0.rawValue]
            }
        }
        if role == .tableText
        {
            return [PaletteRole.tableBackground, .tableHeaderBackground, .rowAlternate, .columnAlternate].compactMap
            {
                values[$0.rawValue]
            }
        }
        let tableSurfaces: [PaletteRole: PaletteRole] = [
            .tableHeaderText: .tableHeaderBackground, .tableFooterText: .tableFooterBackground,
            .firstColumnText: .firstColumnBackground, .lastColumnText: .lastColumnBackground
        ]
        if let surface = tableSurfaces[role]
        {
            return [values[surface.rawValue] ?? ""]
        }
        if role == .calloutText || role == .calloutBorder
        {
            return [values[PaletteRole.calloutBackground.rawValue] ?? ""]
        }
        // Links, captions and inline equations can also occur inside callouts or table cells.
        return PaletteRole.allCases.filter(\.isSurface).compactMap
        {
            values[$0.rawValue]
        }
    }
}
