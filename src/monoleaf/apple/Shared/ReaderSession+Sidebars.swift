// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: aa327453-9581-4685-bb6c-cf6aa2ffb2f3
// Created: 2026
// COMPONENT: File and workspace sidebar restoration
// PURPOSE: Separate durable user layout from transient native presentation.
import Foundation
import SwiftUI

extension ReaderSession
{
    /// Reject a native presentation completion that belongs to the previous document or requested state.
    var inspectorPresentation: Binding<Bool>
    {
        let epoch = documentEpoch
        let requested = annotations.shown
        return Binding(
            get: {
                self.annotations.shown
            },
            set: { shown in
                guard self.documentEpoch == epoch, self.annotations.shown == requested
                else
                {
                    return
                }
                self.annotations.shown = shown
            }
        )
    }

    func sidebarLayoutDidChange()
    {
        guard !restoringSidebarLayout
        else
        {
            return
        }
        rememberedSidebarLayout = SidebarLayout(
            leftShown: showSidebar, leftTab: section,
            rightShown: annotations.shown, rightTab: annotations.inspectorTab,
            updatedAt: Date().timeIntervalSince1970
        ).normalized()
        checkpoint()
        rememberWorkspace()
    }

    func restoreSidebarLayout(file: SidebarLayout?, workspace: SidebarLayout? = nil)
    {
        rememberedSidebarLayout = SidebarLayout.latest(file: file, workspace: workspace)
        resumeSidebarPresentation()
    }

    func resumeSidebarPresentation()
    {
        let layout = sidebarSettings.rememberLayout ? rememberedSidebarLayout ?? SidebarLayout() : SidebarLayout()
        let restoring = restoringSidebarLayout
        restoringSidebarLayout = true
        defer { restoringSidebarLayout = restoring }
        section = layout.leftTab
        annotations.inspectorTab = layout.rightTab
        showSidebar = layout.leftShown && !compactNavigation
        annotations.shown = layout.rightShown
    }

    /// Inactive mobile sessions and compact navigation sheets must not replace the remembered layout.
    func hideSidebarPresentation(leftOnly: Bool = false)
    {
        let restoring = restoringSidebarLayout
        restoringSidebarLayout = true
        defer { restoringSidebarLayout = restoring }
        showSidebar = false
        if !leftOnly
        {
            annotations.shown = false
        }
    }

    func setCompactNavigation(_ compact: Bool)
    {
        compactNavigation = compact
        resumeSidebarPresentation()
    }
}
