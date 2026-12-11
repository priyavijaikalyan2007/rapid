// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: bbc2241b-0ff8-4568-be55-531b6f6bb47e
// COMPONENT: Native reading-editor typography
// PURPOSE: Resolve installed font families and preserve platform accessibility sizing.
import SwiftUI
#if os(macOS)
import AppKit
#else
import UIKit
#endif

enum NativeEditorFont
{
    #if os(macOS)
    static func resolve(family: String, size: Double) -> NSFont
    {
        let fallback = NSFont.monospacedSystemFont(ofSize: size, weight: .regular)
        guard family != "ui-monospace", !family.isEmpty
        else
        {
            return fallback
        }
        return NSFont(descriptor: NSFontDescriptor().withFamily(family), size: size) ?? fallback
    }
    #else
    static func resolve(family: String, size: Double) -> UIFont
    {
        let base = family == "ui-monospace" || family.isEmpty
            ? UIFont.monospacedSystemFont(ofSize: size, weight: .regular)
            : UIFont(descriptor: UIFontDescriptor().withFamily(family), size: size)
        return UIFontMetrics.default.scaledFont(for: base)
    }
    #endif

    static func display(family: String, size: Double) -> Font
    {
        Font(resolve(family: family, size: size))
    }
}
