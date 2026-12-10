// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 74c64f51-9095-4b58-88c6-4a248409a975
// COMPONENT: Native Start and restored document tabs
// PURPOSE: Select Start on normal launch while preserving every previous document descriptor behind it.
import AppKit

extension AppDelegate
{
    func saveTabs()
    {
        let arguments = ProcessInfo.processInfo.arguments
        guard !restoringTabs, !arguments.contains("--demo"), !arguments.contains("--smoke-test")
        else
        {
            return
        }
        DocumentTabsStore(defaults: .standard).save(controllers.compactMap
        {
            $0.session.state ?? $0.pendingRecord
        })
    }

    func restoreTabs(_ savedRecords: [ReadingState]? = nil)
    {
        restoringTabs = true
        let start = createWindow()
        var previous = start.window
        for saved in savedRecords ?? DocumentTabsStore(defaults: .standard).load()
        {
            let record = saved.relocated(
                from: ReadingDataDirectory.legacy(in: .applicationSupportDirectory),
                to: ReadingDataDirectory.canonical(in: .applicationSupportDirectory)
            )
            let controller = ReaderWindowController(application: self)
            controller.pendingRecord = record
            controller.session.isSuspended = true
            controller.window?.title = record.title
            controllers.append(controller)
            if let previous, let window = controller.window
            {
                previous.addTabbedWindow(window, ordered: .above)
            }
            previous = controller.window
        }
        start.window?.tabGroup?.selectedWindow = start.window
        restoringTabs = false
        start.showWindow(nil)
        start.window?.makeKeyAndOrderFront(nil)
    }

    @objc func showStart(_ sender: Any?)
    {
        if let start = controllers
            .first(where: {
                $0.session.url == nil && $0.session.root == nil && $0.pendingRecord == nil
            })
        {
            start.showWindow(nil)
            start.window?.makeKeyAndOrderFront(nil)
        }
        else
        {
            createWindow(tabbedWith: current)
        }
    }

    @objc func showReadingLibrary(_ sender: Any?)
    {
        let controller = current ?? createWindow()
        controller.session.showReadingLibrary = true
    }
}
