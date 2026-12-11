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
                if !shown && (self.sidebarWindowResizing || !self.sidebarSizing.rightShown)
                {
                    let restoring = self.restoringSidebarLayout
                    self.restoringSidebarLayout = true
                    self.annotations.shown = shown
                    self.restoringSidebarLayout = restoring
                }
                else
                {
                    self.annotations.shown = shown
                }
            }
        )
    }

    var sidebarSizing: SidebarSizing
    {
        SidebarSizing(layout: requestedSidebarLayout, available: compactNavigation ? .infinity : sidebarAvailableWidth)
    }

    func sidebarLayoutDidChange(
        leadingVisibilityChanged: Bool = false, trailingVisibilityChanged: Bool = false
    )
    {
        guard !restoringSidebarLayout
        else
        {
            return
        }
        var layout = requestedSidebarLayout
        if leadingVisibilityChanged
        {
            layout.leftShown = showSidebar
        }
        if trailingVisibilityChanged
        {
            layout.rightShown = annotations.shown
        }
        layout.leftTab = section
        layout.rightTab = annotations.inspectorTab
        saveSidebarLayout(layout)
    }

    func recordSidebarWidth(_ width: Double, leading: Bool)
    {
        guard width.isFinite, width >= (leading ? 250 : 260), width <= (leading ? 420 : 480)
        else
        {
            return
        }
        var layout = requestedSidebarLayout
        let previous = leading ? layout.leftWidth : layout.rightWidth
        guard abs((previous ?? (leading ? 280 : 320)) - width) > 0.5
        else
        {
            return
        }
        if leading
        {
            layout.leftWidth = width
        }
        else
        {
            layout.rightWidth = width
        }
        layout.updatedAt = Date().timeIntervalSince1970
        requestedSidebarLayout = layout
        rememberedSidebarLayout = layout
        state?.sidebarLayout = layout
        sidebarWidthsDirty = true
        sidebarWidthSaveTask?.cancel()
        sidebarWidthSaveTask = Task
        { @MainActor [weak self] in
            do
            {
                try await Task.sleep(for: .milliseconds(150))
            }
            catch
            {
                return
            }
            self?.flushSidebarWidthChanges()
        }
    }

    func flushSidebarWidthChanges()
    {
        guard sidebarWidthsDirty
        else
        {
            return
        }
        sidebarWidthsDirty = false
        sidebarWidthSaveTask?.cancel()
        sidebarWidthSaveTask = nil
        checkpoint()
        rememberWorkspace()
        if !compactNavigation
        {
            resumeSidebarPresentation()
        }
        objectWillChange.send()
    }

    private func saveSidebarLayout(_ layout: SidebarLayout)
    {
        sidebarWidthSaveTask?.cancel()
        sidebarWidthSaveTask = nil
        sidebarWidthsDirty = false
        var saved = layout.normalized()
        saved.updatedAt = Date().timeIntervalSince1970
        requestedSidebarLayout = saved
        rememberedSidebarLayout = saved
        checkpoint()
        rememberWorkspace()
        if !compactNavigation
        {
            resumeSidebarPresentation()
        }
    }

    func updateSidebarAvailableWidth(_ width: Double)
    {
        guard width.isFinite, width > 0
        else
        {
            return
        }
        let previous = sidebarSizing
        sidebarAvailableWidth = width
        let current = sidebarSizing
        if previous != current || (!compactNavigation && showSidebar != current.leftShown) ||
            annotations.shown != current.rightShown
        {
            resumeSidebarPresentation()
        }
    }

    var navigationPresentation: Binding<NavigationSplitViewVisibility>
    {
        Binding(
            get: {
                self.showSidebar ? .all : .detailOnly
            },
            set: { visibility in
                let shown = visibility != .detailOnly
                let transient = !shown && (self.sidebarWindowResizing || !self.sidebarSizing.leftShown)
                let restoring = self.restoringSidebarLayout
                self.restoringSidebarLayout = restoring || transient
                self.showSidebar = shown
                self.restoringSidebarLayout = restoring
            }
        )
    }

    func restoreSidebarLayout(file: SidebarLayout?, workspace: SidebarLayout? = nil)
    {
        rememberedSidebarLayout = SidebarLayout.latest(file: file, workspace: workspace)
        requestedSidebarLayout = sidebarSettings
            .rememberLayout ? rememberedSidebarLayout ?? SidebarLayout() : SidebarLayout()
        resumeSidebarPresentation()
    }

    func resumeSidebarPresentation()
    {
        let layout = requestedSidebarLayout
        let sizing = sidebarSizing
        let restoring = restoringSidebarLayout
        restoringSidebarLayout = true
        defer { restoringSidebarLayout = restoring }
        section = layout.leftTab
        annotations.inspectorTab = layout.rightTab
        showSidebar = sizing.leftShown && !compactNavigation
        annotations.shown = sizing.rightShown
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
