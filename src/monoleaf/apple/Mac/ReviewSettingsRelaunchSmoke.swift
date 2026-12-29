// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: e5c4e2d0-d99b-4604-982b-9cb92805a5f2
// COMPONENT: Cross-process settings acceptance
// PURPOSE: Exercise real session startup, old settings dismissal and durable reload in an isolated app domain.
import AppKit
import Foundation

@MainActor enum ReviewSettingsRelaunchSmoke
{
    static func run(application: AppDelegate, write: Bool) async throws -> [String: Any]
    {
        let arguments = ProcessInfo.processInfo.arguments
        guard let index = arguments.firstIndex(of: "--settings-session"), arguments.indices.contains(index + 1),
              let id = UUID(uuidString: arguments[index + 1]),
              let defaults = UserDefaults(suiteName: "us.outcrop.Monoleaf.settings-relaunch.\(id.uuidString)")
        else
        {
            throw ReaderFailure.unavailable
        }
        if arguments.contains("--external-export-smoke"), let session = application.current?.session
        {
            return try await ReviewExportAccessSmoke.run(session: session, id: id, write: write)
        }
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("monoleaf-settings-relaunch-\(id.uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let source = directory.appendingPathComponent("Settings.md")
        if write
        {
            try "# Settings recovery\n\nSynthetic settings fixture.\n".write(
                to: source, atomically: true, encoding: .utf8
            )
        }
        let database = directory.appendingPathComponent("workspaces.sqlite")
        let start = ReaderSession(
            defaults: defaults, storageDirectory: directory, workspaceLibrary: WorkspaceLibrary(databaseURL: database)
        )
        let document = ReaderSession(defaults: defaults, storageDirectory: directory)
        defer
        {
            document.close()
            start.close()
        }
        var checks = try await windowPlacement(
            application: application,
            defaults: defaults,
            name: "Monoleaf-Process-Window-QA-\(id.uuidString)",
            write: write
        )
        if write
        {
            start.previewSettings.preferences.width = 620
            start.previewSettings.preferences.height = 440
            start.previewSettings.remember(width: 760, height: 520)
        }
        else
        {
            checks["previewSizeAcrossProcessRestart"] = start.previewSettings.preferences.width == 620 &&
                start.previewSettings.preferences.height == 440 &&
                start.previewSettings.preferences.effectiveWidth == 760 &&
                start.previewSettings.preferences.effectiveHeight == 520
        }
        let expected = preferences()
        if !write
        {
            checks["appDefaultsAcrossProcessRestart"] = start.preferences == expected
        }
        document.open(source)
        try await waitForOpen(document)
        if write
        {
            document.section = "Links"
            document.showSidebar = true
            document.annotations.inspectorTab = "Notes"
            document.annotations.shown = true
            document.recordSidebarWidth(390, leading: true)
            document.recordSidebarWidth(450, leading: false)
            document.preferences = expected
            document.state?.zoom = 1.4
            document.state?.anchor = "settings-recovery"
            document.checkpoint()
            // Refresh an already-created Start session when Settings opens.
            start.showSettings = true
            checks["existingStartRefreshesDefaults"] = start.preferences == expected
            start.finishSettings()
            // Merely viewing an older file's settings must not change defaults for new files.
            document.restorePreferences(ReaderPreferences())
            document.showSettings = true
            checks["documentOverrideRemainsExplicit"] = document.preferences == ReaderPreferences()
            document.finishSettings()
            checks["passiveDismissalKeepsNewDefaults"] = ReaderPreferences.forDocument(
                saved: nil, defaultsData: defaults.data(forKey: "reader-defaults")
            ) == expected
            document.restorePreferences(expected)
        }
        else
        {
            checks["sidebarWidthsAcrossProcessRestart"] = document.rememberedSidebarLayout?.leftWidth == 390 &&
                document.rememberedSidebarLayout?.rightWidth == 450
            checks["sidebarLayoutAcrossProcessRestart"] = document.showSidebar && document.section == "Links" &&
                document.annotations.shown && document.annotations.inspectorTab == "Notes"
            checks["documentSettingsAcrossProcessRestart"] = document.preferences == expected
            checks["readingPositionAcrossProcessRestart"] = document.state?.zoom == 1.4 &&
                document.state?.anchor == "settings-recovery"
        }
        checks["workspaceHistoryAcrossProcessRestart"] = try await workspaceHistory(
            start, directory: directory, database: database, write: write
        )
        return [
            "phase": write ? "write" : "verify",
            "checks": checks,
            "passed": checks.values.allSatisfy
            {
                $0
            }
        ]
    }

    /// Exercise the Start card action in a new process, including a stale sibling in the same database.
    private static func workspaceHistory(
        _ start: ReaderSession, directory: URL, database: URL, write: Bool
    ) async throws -> Bool
    {
        let folder = directory.appendingPathComponent("Project", isDirectory: true)
        let file = folder.appendingPathComponent("Second.md")
        if write
        {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            for source in [folder.appendingPathComponent("First.md"), file]
            {
                try "# Workspace".write(to: source, atomically: true, encoding: .utf8)
            }
            start.open(file, folder: folder)
            try await waitForOpen(start)
            return try await seedStaleSibling(start, directory: directory, database: database)
        }
        await start.workspaces.refresh()
        guard start.url == nil, start.root == nil, start.workspaces.records.count == 2,
              let record = start.workspaces.records.first(where: {
                  $0.path == folder.path
              })
        else
        {
            return false
        }
        start.switchWorkspace(record)
        try await waitForOpen(start)
        return DocumentPresentation.isSelected(start.url, file: file) &&
            DocumentPresentation.isSelected(start.root, file: folder) && start.section == "Contents"
    }

    private static func seedStaleSibling(_ session: ReaderSession, directory: URL, database: URL) async throws -> Bool
    {
        session.section = "Contents"
        session.rememberWorkspace()
        for _ in 0 ..< 100
        {
            if session.workspaces.records.first?.sidebarLayout?.leftTab == "Contents"
            {
                let stale = WorkspaceRecord(
                    folder: directory.appendingPathComponent("Sibling"),
                    document: session.state
                )
                let payload = String(decoding: try JSONEncoder().encode(stale), as: UTF8.self)
                try SQLiteDatabase(url: database).execute(
                    "INSERT INTO workspaces VALUES(?,1,?)", [stale.id, payload]
                )
                return true
            }
            try await Task.sleep(for: .milliseconds(25))
        }
        return false
    }

    private static func windowPlacement(
        application: AppDelegate, defaults: UserDefaults, name: String, write: Bool
    ) async throws -> [String: Bool]
    {
        let settings = WindowPlacementSettings(defaults: defaults)
        let retained = settings.restorePosition && settings.restoreSize
        if write
        {
            settings.restorePosition = true
            settings.restoreSize = true
        }
        let controller = ReaderWindowController(
            application: application, windowPlacementName: name, windowPlacementDefaults: defaults
        )
        application.controllers.append(controller)
        defer
        {
            controller.close()
            if !write
            {
                NSWindow.removeFrame(usingName: name)
            }
        }
        guard let window = controller.window, let screen = NSScreen.main
        else
        {
            throw ReaderFailure.unavailable
        }
        if write
        {
            let visible = screen.visibleFrame
            let desired = NSRect(
                x: visible.minX + 48,
                y: visible.minY + 42,
                width: min(940, visible.width - 96),
                height: min(620, visible.height - 84)
            )
            controller.showWindow(nil)
            window.makeKeyAndOrderFront(nil)
            window.setFrame(desired, display: true)
            try await Task.sleep(for: .milliseconds(150))
            defaults.set(NSStringFromRect(window.frame), forKey: "expected-window-frame")
            return ["regularFrameSavedBeforeExit": UserDefaults.standard
                .string(forKey: "NSWindow Frame \(name)") != nil]
        }
        guard let saved = defaults.string(forKey: "expected-window-frame")
        else
        {
            throw ReaderFailure.unavailable
        }
        let expected = NSRectFromString(saved)
        controller.showWindow(nil)
        window.makeKeyAndOrderFront(nil)
        try await Task.sleep(for: .milliseconds(150))
        return [
            "windowPlacementAcrossProcessRestart": window.frame == expected,
            "windowRestorationChoicesAcrossProcessRestart": retained
        ]
    }

    private static func preferences() -> ReaderPreferences
    {
        var value = ReaderPreferences()
        value.showLineNumbers = true
        value.showSectionNumbers = true
        value.fontFamily = "JetBrains Mono"
        value.headingFontFamily = "Courier"
        value.tableFontFamily = "Menlo"
        value.characterSpacing = 0.13
        value.lineHeight = 2.1
        value.pageWidth = 840
        value.tableAppearance.headerRow = false
        value.tableAppearance.footerRow = true
        value.tableAppearance.lastColumn = true
        value.inspectorAppearance.notesFontFamily = "Courier"
        value.inspectorAppearance.annotationSize = 21
        value.inspectorAppearance.notesSize = 23
        value.palette.preset("blue-amber", dark: true)
        value.palette.preset("high-contrast", dark: false)
        value.exportBorderWidth = 0.5
        value.palette.set(role: .exportAnnotationBorder, choice: "teal", dark: false)
        value.palette.set(role: .exportNotesBackground, choice: "gray", dark: true)
        value.exportOptions.includeAnnotations = false
        value.exportOptions.layout = .inline
        value.exportOptions.metadata = .init(timestamps: true, identities: true)
        value.exportDestination = .currentFile
        value.exportCleanup = .ask
        value.normalize()
        return value
    }

    private static func waitForOpen(_ session: ReaderSession) async throws
    {
        for _ in 0 ..< 200
        {
            if session.url != nil, session.state != nil, session.annotations.ready
            {
                return
            }
            try await Task.sleep(for: .milliseconds(25))
        }
        throw ReaderFailure.unavailable
    }
}
