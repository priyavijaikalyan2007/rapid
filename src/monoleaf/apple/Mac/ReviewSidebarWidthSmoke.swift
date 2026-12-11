// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: 42faf629-b8f1-4a28-9eb4-2ddbf4beb0ce
// Created: 2026
// COMPONENT: Native preferred sidebar width acceptance
// PURPOSE: Verify real split-view widths and preservation through constrained window changes.
import AppKit
import WebKit

@MainActor enum ReviewSidebarWidthSmoke
{
    static func run(application: AppDelegate) async throws -> [String: Bool]
    {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("Monoleaf-Widths-\(UUID())")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        let file = root.appendingPathComponent("Widths.md")
        try "# Preferred widths\n\nSynthetic reader text.\n".write(to: file, atomically: true, encoding: .utf8)
        let first = create(application, root: root, file: file)
        defer { first.close() }
        try await loaded(first)
        first.session.annotations.shown = true
        first.session.annotations.inspectorTab = "Notes"
        resize(first, width: 1400)
        let views = try await probes(first)
        try await Task.sleep(for: .milliseconds(350))
        try await userResize(views.left, width: 390)
        try await userResize(views.right, width: 450)
        try await Task.sleep(for: .milliseconds(350))
        let measured = width(views.left) == 390 && width(views.right) == 450
        let captured = preferred(first.session)
        try await userResize(views.left, width: 330, user: false)
        let automaticIgnored = preferred(first.session)
        try await userResize(views.left, width: 390)
        first.session.section = "Links"
        let tabsKeptWidths = preferred(first.session)
        resize(first, width: 1000)
        try await Task.sleep(for: .milliseconds(350))
        let fallback = width(views.left) == 280 && width(views.right) == 320 && preferred(first.session)
        resize(first, width: 650)
        try await Task.sleep(for: .milliseconds(350))
        let collapsed = !first.session.showSidebar && first.session.requestedSidebarLayout
            .leftShown && preferred(first.session)
        first.session.annotations.inspectorTab = "Annotations"
        let hiddenKept = first.session.rememberedSidebarLayout?.leftShown == true && preferred(first.session)
        resize(first, width: 1400)
        try await Task.sleep(for: .milliseconds(350))
        let recovered = first.session.showSidebar && width(views.left) == 390 && width(views.right) == 450
        first.close()
        let second = create(application, root: root, file: file)
        defer { second.close() }
        try await loaded(second)
        resize(second, width: 1400)
        let restored = try await probes(second)
        try await Task.sleep(for: .milliseconds(350))
        return [
            "nativeUserDividerWidthsCaptured": measured && captured,
            "automaticNativeResizeDoesNotReplacePreferences": automaticIgnored,
            "helperSubviewsDoNotChangeDividerIndexes": arrangedPanes(),
            "tabChangesPreservePreferredWidths": tabsKeptWidths,
            "regularWidthFallbackPreservesPreferences": fallback,
            "narrowWindowCollapsePreservesPreferences": collapsed,
            "otherTabEditsDoNotRememberTemporaryCollapse": hiddenKept,
            "largerWindowRestoresPreferredWidths": recovered,
            "reopenedWindowRestoresActualDividerWidths": width(restored.left) == 390 && width(restored.right) == 450
        ]
    }

    private static func create(_ application: AppDelegate, root: URL, file: URL) -> ReaderWindowController
    {
        let controller = ReaderWindowController(
            application: application,
            storageDirectory: root.appendingPathComponent("Data")
        )
        application.controllers.append(controller)
        controller.showWindow(nil)
        controller.window?.makeKeyAndOrderFront(nil)
        controller.session.open(file)
        return controller
    }

    private static func resize(_ controller: ReaderWindowController, width: CGFloat)
    {
        guard let window = controller.window
        else
        {
            return
        }
        var frame = window.frame
        frame.size.width = width
        window.setFrame(frame, display: true)
        controller.session.updateSidebarAvailableWidth(window.contentLayoutRect.width)
    }

    private static func loaded(_ controller: ReaderWindowController) async throws
    {
        for _ in 0 ..< 200
        {
            if !controller.session.isLoading, controller.session.annotations.ready
            {
                return
            }
            try await Task.sleep(for: .milliseconds(25))
        }
        throw ReaderFailure.unavailable
    }

    private static func probes(_ controller: ReaderWindowController) async throws
        -> (left: SidebarWidthView, right: SidebarWidthView)
    {
        for _ in 0 ..< 200
        {
            let candidates = controller.window?.contentView.map
            {
                descendants($0)
            } ?? []
            if let left = candidates.first(where: {
                   $0.leading && $0.nativePane() != nil
               }),
               let right = candidates.first(where: {
                   !$0.leading && $0.nativePane() != nil
               }),
               (width(left) ?? 0) >= 250, (width(right) ?? 0) >= 260
            {
                return (left, right)
            }
            try await Task.sleep(for: .milliseconds(25))
        }
        throw ReaderFailure.unavailable
    }

    private static func descendants(_ view: NSView) -> [SidebarWidthView]
    {
        (view as? SidebarWidthView).map
        {
            [$0]
        } ?? view.subviews.flatMap
        {
            descendants($0)
        }
    }

    private static func userResize(_ view: SidebarWidthView, width: CGFloat, user: Bool = true) async throws
    {
        try await withCheckedThrowingContinuation
        { (continuation: CheckedContinuation<Void, Error>) in
            DispatchQueue.main.async
            {
                guard let pane = view.nativePane()
                else
                {
                    continuation.resume(throwing: ReaderFailure.unavailable)
                    return
                }
                let frame = pane.split.arrangedSubviews[pane.index].frame
                let divider = view.leading ? pane.index : pane.index - 1
                let position = view.leading ? frame.minX + width : frame.maxX - width
                pane.split.setPosition(position, ofDividerAt: divider)
                pane.split.layoutSubtreeIfNeeded()
                // Test our receiver without broadcasting a fake native tracking-loop event to SwiftUI.
                view.splitResized(Notification(
                    name: NSSplitView.didResizeSubviewsNotification,
                    object: pane.split,
                    userInfo: [
                        "NSSplitViewUserResizeKey": user ? 1 : 0,
                        "NSSplitViewDividerIndex": divider
                    ]
                ))
                continuation.resume()
            }
        }
    }

    private static func arrangedPanes() -> Bool
    {
        let split = NSSplitView(frame: NSRect(x: 0, y: 0, width: 1000, height: 500))
        split.isVertical = true
        split.arrangesAllSubviews = false
        split.addSubview(NSView(frame: .zero))
        let first = NSView(frame: NSRect(x: 0, y: 0, width: 280, height: 500))
        split.addArrangedSubview(first)
        split.addArrangedSubview(NSView(frame: NSRect(x: 281, y: 0, width: 719, height: 500)))
        let probe = SidebarWidthView()
        first.addSubview(probe)
        return probe.nativePane()?.index == 0 && split.arrangedSubviews.count == 2 && split.subviews.count == 3
    }

    private static func width(_ view: SidebarWidthView) -> CGFloat?
    {
        view.nativePane().map
        {
            $0.split.arrangedSubviews[$0.index].frame.width
        }
    }

    private static func preferred(_ session: ReaderSession) -> Bool
    {
        session.rememberedSidebarLayout?.leftWidth == 390 && session.rememberedSidebarLayout?.rightWidth == 450
    }
}
