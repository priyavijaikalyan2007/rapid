// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 81e3b313-c0a5-4912-bf39-0d972f218cf1
// COMPONENT: Native Start and tab acceptance
// PURPOSE: Exercise real Mac tab restoration with synthetic descriptors and no personal defaults or documents.
import AppKit

@MainActor enum ReviewStartTabsSmoke
{
    static func run(application: AppDelegate) async throws -> [String: Any]
    {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("monoleaf-start-tabs-\(UUID())")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        var records: [ReadingState] = []
        for name in ["One", "Two"]
        {
            let file = root.appendingPathComponent(name + ".md")
            try "# Restored \(name)\n\nA synthetic restored document.\n".write(
                to: file,
                atomically: true,
                encoding: .utf8
            )
            var record = ReadingState(id: try DocumentAccess.identity(file), path: file.path, accessedAt: 1)
            record.zoom = 1.25
            record.rootPath = root.path
            records.append(record)
        }
        let previous = application.controllers.count
        application.restoreTabs(records)
        let restored = Array(application.controllers.dropFirst(previous))
        guard restored.count == 3, let start = restored.first,
              let second = restored.last
        else
        {
            throw ReaderFailure.unavailable
        }
        try await Task.sleep(for: .milliseconds(300))
        let selected = application.current === start && start.window?.tabGroup?.selectedWindow === start.window
        let suspended = restored.dropFirst()
            .allSatisfy
            {
                $0.pendingRecord != nil && $0.session.isSuspended && $0.session.webView == nil && $0.session.url == nil
            }
        let ordered = start.window?.tabbedWindows?.map(\.title) == ["Start", "One.md", "Two.md"]
        second.showWindow(nil)
        second.window?.makeKeyAndOrderFront(nil)
        var loaded = false
        for _ in 0 ..< 150
        {
            if second.session.rendererReady, !second.session.isLoading,
               try await second.session.webView?
                   .evaluateJavaScript("!!document.getElementById('restored-two')") as? Bool == true
            {
                loaded = true
                break
            }
            try await Task.sleep(for: .milliseconds(100))
        }
        application.showStart(nil)
        try await Task.sleep(for: .milliseconds(300))
        return [
            "explicitTabPositionOverridesCachedHistory": try await explicitPosition(root: root, record: records[0]),
            "startSelectedAfterRestore": selected,
            "restoredTabsInitiallySuspended": suspended,
            "restoredTabsKeepOrder": ordered,
            "restoredTabLoadsOnSelection": loaded && second.pendingRecord == nil && second.session.state?.zoom == 1.25,
            "startCanBeSelectedAgain": application.current === start && start.session.webView == nil
        ]
    }

    private static func explicitPosition(root: URL, record: ReadingState) async throws -> Bool
    {
        let data = root.appendingPathComponent("ReadingData")
        let store = try HistoryStore(url: data.appendingPathComponent("history.sqlite"))
        var cached = record
        cached.zoom = 2
        cached.offset = 999
        try store.record(cached)
        let probe = ReaderSession(storageDirectory: data)
        probe.reopen(record)
        for _ in 0 ..< 100
        {
            if probe.state != nil
            {
                break
            }
            try await Task.sleep(for: .milliseconds(25))
        }
        let resumed = probe.state?.zoom == record.zoom && probe.state?.offset == record.offset
        probe.close()
        return resumed
    }
}
