// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: 8e1da86c-8304-4e3e-93fb-8fe358caa7ee
// Created: 2026
// COMPONENT: Native sidebar restoration acceptance
// PURPOSE: Verify real file/workspace panes and transient presentation with synthetic documents.
import AppKit
import WebKit

@MainActor enum ReviewSidebarSmoke
{
    static func run(application: AppDelegate) async throws -> [String: Bool]
    {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("Monoleaf-Sidebars-\(UUID())")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        let file = root.appendingPathComponent("Alone.md")
        let folder = root.appendingPathComponent("Workspace")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        for source in [file, folder.appendingPathComponent("One.md"), folder.appendingPathComponent("Two.md")]
        {
            try "# Sidebar fixture\n\nSynthetic reading text.\n".write(to: source, atomically: true, encoding: .utf8)
        }
        let first = create(application: application, file: file, directory: root.appendingPathComponent("ReadingData"))
        try await loaded(first.session, file: file)
        configure(first.session, shown: true, left: "Contents", right: "Notes")
        first.close()
        let second = create(application: application, file: file, directory: root.appendingPathComponent("ReadingData"))
        defer { second.close() }
        try await loaded(second.session, file: file)
        var report = ["standaloneOpenSidebarsAndTabsRestore": matches(
            second.session,
            shown: true,
            left: "Contents",
            right: "Notes"
        )]
        configure(second.session, shown: false, left: "History", right: "Annotations")
        second.close()
        let third = create(application: application, file: file, directory: root.appendingPathComponent("ReadingData"))
        defer { third.close() }
        try await loaded(third.session, file: file)
        report["closedSidebarsRetainSelectedTabs"] = matches(
            third.session,
            shown: false,
            left: "History",
            right: "Annotations"
        )
        let one = folder.appendingPathComponent("One.md")
        third.session.openWorkspace(folder)
        try await loaded(third.session, file: one)
        report["newWorkspaceHasIndependentLayout"] = matches(
            third.session,
            shown: true,
            left: "Files",
            right: "Annotations",
            rightShown: false
        )
        configure(third.session, shown: true, left: "Links", right: "Notes")
        third.session.recordSidebarWidth(365, leading: true)
        third.session.recordSidebarWidth(430, leading: false)
        third.session.flushSidebarWidthChanges()
        try await workspaceSaved(third.session, folder: folder)
        let two = folder.appendingPathComponent("Two.md")
        third.session.open(two, folder: folder)
        try await loaded(third.session, file: two)
        report["workspaceLayoutFollowsFiles"] = matches(third.session, shown: true, left: "Links", right: "Notes")
        report["workspaceFileSwitchPreservesPreferredWidths"] = third.session.rememberedSidebarLayout?
            .leftWidth == 365 &&
            third.session.rememberedSidebarLayout?.rightWidth == 430
        let oldInspectorBinding = third.session.inspectorPresentation
        third.session.open(file)
        try await loaded(third.session, file: file)
        oldInspectorBinding.wrappedValue = true
        report["staleInspectorTransitionCannotOverwriteRestoredState"] = !third.session.annotations.shown
        report["standaloneLayoutRemainsIndependent"] = matches(
            third.session,
            shown: false,
            left: "History",
            right: "Annotations"
        )
        third.session.openWorkspace(folder)
        try await loaded(third.session, file: two)
        report["workspaceSwitchRestoresLayout"] = matches(third.session, shown: true, left: "Links", right: "Notes")
        third.session.hideSidebarPresentation()
        third.session.checkpoint()
        third.session.resumeSidebarPresentation()
        report["inactivePresentationDoesNotSaveClosedPanes"] = matches(
            third.session,
            shown: true,
            left: "Links",
            right: "Notes"
        )
        third.session.setCompactNavigation(true)
        let sheetHidden = !third.session.showSidebar && third.session.rememberedSidebarLayout?.leftShown == true
        third.session.setCompactNavigation(false)
        report["compactNavigationPreservesRememberedLayout"] = sheetHidden && third.session.showSidebar
        third.session.sidebarSettings.rememberLayout = false
        third.session.open(file)
        try await loaded(third.session, file: file)
        report["sidebarRestorationOptOutUsesDefaults"] = matches(
            third.session,
            shown: true,
            left: "Files",
            right: "Annotations",
            rightShown: false
        )
        return report
    }

    private static func create(application: AppDelegate, file: URL, directory: URL) -> ReaderWindowController
    {
        let controller = ReaderWindowController(application: application, storageDirectory: directory)
        application.controllers.append(controller)
        controller.showWindow(nil)
        controller.window?.makeKeyAndOrderFront(nil)
        controller.session.open(file)
        return controller
    }

    private static func configure(_ session: ReaderSession, shown: Bool, left: String, right: String)
    {
        session.section = left
        session.showSidebar = shown
        session.annotations.inspectorTab = right
        session.annotations.shown = shown
    }

    private static func matches(
        _ session: ReaderSession, shown: Bool, left: String, right: String, rightShown: Bool? = nil
    ) -> Bool
    {
        session.showSidebar == shown && session.section == left && session.annotations.inspectorTab == right &&
            session.annotations.shown == (rightShown ?? shown)
    }

    private static func loaded(_ session: ReaderSession, file: URL) async throws
    {
        for _ in 0 ..< 200
        {
            if session.url?.resolvingSymlinksInPath() == file.resolvingSymlinksInPath(), !session.isLoading,
               session.annotations.ready,
               try await session.webView?
                   .evaluateJavaScript("!!document.getElementById('sidebar-fixture')") as? Bool == true
            {
                return
            }
            try await Task.sleep(for: .milliseconds(25))
        }
        throw ReaderFailure.unavailable
    }

    private static func workspaceSaved(_ session: ReaderSession, folder: URL) async throws
    {
        for _ in 0 ..< 100
        {
            if try await session.workspaces.find(folder: folder)?.sidebarLayout == session.rememberedSidebarLayout
            {
                return
            }
            try await Task.sleep(for: .milliseconds(25))
        }
        throw ReaderFailure.unavailable
    }
}
