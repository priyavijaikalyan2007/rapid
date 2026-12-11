// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: d8666e38-304f-45ec-86c9-6b649468e4ab
// Created: 2026
// COMPONENT: Temporary sidebar presentation policy
// PURPOSE: Fit panes without replacing preferred widths or visibility.
import Foundation

struct SidebarSizing: Equatable
{
    var leftWidth: Double
    var rightWidth: Double
    var leftShown: Bool
    var rightShown: Bool

    init(layout: SidebarLayout, available: Double)
    {
        let saved = layout.normalized()
        leftWidth = saved.leftWidth ?? 280
        rightWidth = saved.rightWidth ?? 320
        leftShown = saved.leftShown
        rightShown = saved.rightShown
        if requiredWidth > available
        {
            leftWidth = 280
            rightWidth = 320
        }
        if requiredWidth > available
        {
            leftShown = false
        }
        if requiredWidth > available
        {
            rightShown = false
        }
    }

    private var requiredWidth: Double
    {
        322 + (leftShown ? leftWidth : 0) + (rightShown ? rightWidth : 0)
    }
}
