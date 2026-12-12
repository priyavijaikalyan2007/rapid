// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 311c0738-a80a-4142-8ea6-ceace711cd7e
// COMPONENT: Local Markdown previews
// PURPOSE: Render bounded local content and preserve preferred preview dimensions.
import Foundation

struct LinkPreviewPreferences: Codable, Equatable
{
    var width = 480.0
    var height = 360.0
    var rememberLastSize = true
    var lastWidth: Double?
    var lastHeight: Double?

    var effectiveWidth: Double
    {
        rememberLastSize ? lastWidth ?? width : width
    }

    var effectiveHeight: Double
    {
        rememberLastSize ? lastHeight ?? height : height
    }

    mutating func normalize()
    {
        width = width.isFinite ? min(1200, max(240, width)) : 480
        height = height.isFinite ? min(1000, max(180, height)) : 360
        if let lastWidth, let lastHeight,
           lastWidth.isFinite, lastHeight.isFinite,
           (240 ... 1200).contains(lastWidth), (180 ... 1000).contains(lastHeight)
        {
            return
        }
        lastWidth = nil
        lastHeight = nil
    }
}
