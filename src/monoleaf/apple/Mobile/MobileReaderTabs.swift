// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: d0ff5eca-edb3-4425-b6f8-a3109457aa6c
// COMPONENT: Mobile document session coordinator
// PURPOSE: Configure every document tab and retain stable selection while pending notes finish saving.
// FLOW: Native tab action -> stable identity -> reader session -> existing persistence services.
import SwiftUI
import OSLog

@MainActor
final class MobileReaderTabs: ObservableObject
{
    @Published private(set) var selection: DocumentTabSelection
    @Published private(set) var current: ReaderSession
    private var sessions: [UUID: ReaderSession]
    private var pendingRecords: [UUID: ReadingState] = [:]
    private let tabStore: DocumentTabsStore

    init()
    {
        let id = UUID()
        let session = Self.makeSession()
        current = session
        sessions = [id: session]
        selection = DocumentTabSelection(first: id)
        let arguments = ProcessInfo.processInfo.arguments
        let fixture = arguments.contains("--smoke-test") || arguments.contains("--demo")
        let restoreFixture = arguments.contains("--restore-tabs-test")
        tabStore = DocumentTabsStore(defaults: !fixture || restoreFixture ? session.settingsDefaults : nil)
        configure(session, id: id)
        for record in tabStore.load()
        {
            let restoredID = UUID()
            let restored = Self.makeSession()
            restored.isSuspended = true
            sessions[restoredID] = restored
            pendingRecords[restoredID] = record
            configure(restored, id: restoredID)
            selection.append(restoredID)
        }
        selection.select(id)
    }

    // Several iPad windows may become active together. Only one can consume the group inbox.
    private static var readingShares = false

    func openSharedItems()
    {
        guard !Self.readingShares, let inbox = ShareInbox.shared
        else
        {
            return
        }
        Self.readingShares = true
        Task
        {
            defer { Self.readingShares = false }
            do
            {
                while let source = try await Task.detached(priority: .userInitiated, operation: {
                    try inbox.takeNext(documents: .documentsDirectory)
                }).value
                {
                    openShare(source)
                }
            }
            catch
            {
                Logger(subsystem: "us.outcrop.MonoMark", category: "Import").error("Cannot read shared item")
                current.message = "Monoleaf could not read a shared item. Check free space and reopen the app."
            }
        }
    }

    func openShare(_ source: URL)
    {
        if source.isFileURL
        {
            newTab(file: source)
            return
        }
        if current.url != nil || current.root != nil || current.isLoading
        {
            newTab()
        }
        current.beginRemoteImport(source.absoluteString)
    }

    func session(_ id: UUID) -> ReaderSession?
    {
        sessions[id]
    }

    func select(_ id: UUID)
    {
        guard id != selection.selectedID, let session = sessions[id]
        else
        {
            return
        }
        session.setCompactNavigation(current.compactNavigation)
        checkpointCurrent()
        selection.select(id)
        session.rendererReady = false
        session.isSuspended = false
        current = session
        if let saved = pendingRecords[id], session.url == nil, !session.isLoading
        {
            session.reopen(saved)
        }
        persistTabs()
    }

    func newTab(file: URL? = nil, folder: URL? = nil, fragment: String? = nil, history: ReadingNavigationHistory? = nil)
    {
        checkpointCurrent()
        let id = UUID()
        let session = Self.makeSession()
        configure(session, id: id)
        session.setCompactNavigation(current.compactNavigation)
        if let history
        {
            session.navigation = history
        }
        sessions[id] = session
        selection.append(id)
        current = session
        if let file
        {
            session.open(file, folder: folder, fragment: fragment)
        }
        persistTabs()
    }

    func closeCurrent() async
    {
        let id = selection.selectedID
        let closing = current
        guard await closing.annotations.drain()
        else
        {
            closing.message = closing.annotations.error ?? "The reading notes could not be saved."
            return
        }
        var remaining = selection
        guard remaining.remove(id), let next = sessions[remaining.selectedID]
        else
        {
            return
        }
        closing.close()
        sessions.removeValue(forKey: id)
        pendingRecords.removeValue(forKey: id)
        selection = remaining
        next.setCompactNavigation(current.compactNavigation)
        next.rendererReady = false
        next.isSuspended = false
        current = next
        if let saved = pendingRecords[selection.selectedID], next.url == nil
        {
            next.reopen(saved)
        }
        persistTabs()
    }

    func checkpointAll() async
    {
        let opened = Array(sessions.values)
        for session in opened
        {
            session.checkpoint()
            _ = await session.annotations.drain()
        }
        persistTabs()
    }

    func title(_ id: UUID) -> String
    {
        sessions[id]?.url?.lastPathComponent ?? pendingRecords[id]?.title ?? sessions[id]?.root?.lastPathComponent ?? "Start"
    }

    func showStart()
    {
        if let id = selection.ids
            .first(where: {
                sessions[$0]?.url == nil && sessions[$0]?.root == nil && pendingRecords[$0] == nil
            })
        {
            select(id)
        }
        else
        {
            newTab()
        }
    }

    private func persistTabs()
    {
        tabStore.save(selection.ids.compactMap
        {
            sessions[$0]?.state ?? pendingRecords[$0]
        })
    }

    private func checkpointCurrent()
    {
        current.checkpoint()
        current.rendererReady = false
        current.hideSidebarPresentation()
    }

    private static func makeSession() -> ReaderSession
    {
        #if DEBUG
        ReaderSession(defaults: MobileReviewFixture.defaults, storageDirectory: MobileReviewFixture.storageDirectory)
        #else
        ReaderSession()
        #endif
    }

    private func configure(_ session: ReaderSession, id: UUID)
    {
        session.openNewTab = { [weak self, weak session] file, folder, fragment in
            self?.newTab(file: file, folder: folder, fragment: fragment, history: session?.navigationForNewTab())
        }
        session.showStart = { [weak self] in
            self?.showStart()
        }
        session.titleChanged = { [weak self] _ in
            self?.pendingRecords.removeValue(forKey: id)
            self?.persistTabs()
            self?.objectWillChange.send()
        }
    }
}
