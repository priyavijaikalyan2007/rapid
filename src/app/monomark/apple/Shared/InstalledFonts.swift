// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: b86a3d97-3372-49d7-b437-a1a11ec7e1d2
// COMPONENT: Native installed-font catalog
// PURPOSE: Read font families from the operating system rather than a fixed list.
#if os(macOS)
import AppKit
#else
import UIKit
#endif

@MainActor
enum InstalledFonts
{
    /// Read the operating system's fixed-pitch traits rather than guessing from family names.
    static let monospacedFamilies: Set<String> = Set(families.filter
    { family in
        #if os(macOS)
        (NSFontManager.shared.availableMembers(ofFontFamily: family) ?? []).contains
        { member in
            guard let name = member.first as? String, let font = NSFont(name: name, size: 14)
            else
            {
                return false
            }
            return font.fontDescriptor.symbolicTraits.contains(.monoSpace)
        }
        #else
        UIFont.fontNames(forFamilyName: family).contains
        { name in
            UIFont(name: name, size: 14)?.fontDescriptor.symbolicTraits.contains(.traitMonoSpace) == true
        }
        #endif
    })

    static let families: [String] = {
        #if os(macOS)
        NSFontManager.shared.availableFontFamilies
        #else
        UIFont.familyNames
        #endif
    }()
}
