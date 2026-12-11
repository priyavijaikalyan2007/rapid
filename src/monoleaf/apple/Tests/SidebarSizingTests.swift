// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: 66c8a6e2-47fb-4d84-9336-7f73fbd36e53
// Created: 2026
// COMPONENT: Adaptive sidebar width contracts
// PURPOSE: Preserve preferred widths while constrained windows use a temporary layout.
import Foundation
import Testing
@testable import MonoleafCore

struct SidebarSizingTests
{
    private var preferred: SidebarLayout
    {
        var layout = SidebarLayout(leftShown: true, rightShown: true)
        layout.leftWidth = 390
        layout.rightWidth = 450
        return layout
    }

    @Test func wideWindowsUsePreferredWidths()
    {
        let sizing = SidebarSizing(layout: preferred, available: 1400)
        #expect(sizing.leftWidth == 390 && sizing.rightWidth == 450 && sizing.leftShown && sizing.rightShown)
    }

    @Test func mediumWindowsUseRegularWidthsWithoutChangingPreferences()
    {
        let layout = preferred
        let sizing = SidebarSizing(layout: layout, available: 1000)
        #expect(sizing.leftWidth == 280 && sizing.rightWidth == 320 && layout.leftWidth == 390 && layout
            .rightWidth == 450)
    }

    @Test func narrowWindowsCollapseTemporarilyAndLaterRecover()
    {
        let layout = preferred
        let narrow = SidebarSizing(layout: layout, available: 650)
        let wide = SidebarSizing(layout: layout, available: 1400)
        #expect(!narrow.leftShown && narrow.rightShown && wide.leftShown && wide.leftWidth == 390 && wide
            .rightWidth == 450)
    }

    @Test func hiddenPanesDoNotConsumeWidthBudget()
    {
        var layout = preferred
        layout.rightShown = false
        let sizing = SidebarSizing(layout: layout, available: 800)
        #expect(sizing.leftShown && !sizing.rightShown && sizing.leftWidth == 390)
    }

    @Test func legacyLayoutNeedsNoWidths() throws
    {
        let data = Data(#"{"leftShown":true,"leftTab":"Files","rightShown":true,"rightTab":"Notes","updatedAt":1}"#
            .utf8)
        let layout = try JSONDecoder().decode(SidebarLayout.self, from: data)
        #expect(layout.leftWidth == nil && layout.rightWidth == nil)
    }

    @Test func widthsSurvivePayloadRoundTrip() throws
    {
        let decoded = try JSONDecoder().decode(SidebarLayout.self, from: JSONEncoder().encode(preferred))
        #expect(decoded.leftWidth == 390 && decoded.rightWidth == 450)
    }

    @Test func invalidWidthsNormalizeWithoutAffectingTabs()
    {
        var layout = preferred
        layout.leftWidth = .nan
        layout.rightWidth = 99999
        let saved = layout.normalized()
        #expect(saved.leftWidth == nil && saved.rightWidth == 480 && saved.leftTab == "Files")
    }
}
