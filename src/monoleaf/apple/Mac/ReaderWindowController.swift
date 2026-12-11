// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: 1050e185-6e16-4af5-8cc3-65cf250068f4
// Created: 2026
// COMPONENT: Monoleaf platform app
// PURPOSE: Manage native document tabs, scoped full screen, and rendered printing.
// RELATES: ReaderSession.swift, ReaderView.swift
// FLOW: Platform event -> native document window -> reader session.

import AppKit
import SwiftUI
import WebKit

/// Each native document tab owns a session and releases its scope when closed.
@MainActor
final class ReaderWindowController: NSWindowController, NSWindowDelegate
{
    let session: ReaderSession
    var pendingRecord: ReadingState?
    weak var application: AppDelegate?
    private var placementName: String?
    private var restoringWindowFrame = true
    private var nativeFullScreenTransition = false
    private var savedFrame: NSRect?
    private var savedStyle: NSWindow.StyleMask?
    private var savedLevel: NSWindow.Level?
    private var allowClose = false
    private var printJob: ReaderPrintJob?
    private weak var observedTabGroup: NSWindowTabGroup?
    private var tabSelectionObservation: NSKeyValueObservation?
    private var suspensionTask: Task<Void, Never>?

    init(
        application: AppDelegate, windowPlacementName: String? = nil, windowPlacementDefaults: UserDefaults? = nil,
        storageDirectory: URL? = nil
    )
    {
        session = ReaderSession(defaults: windowPlacementDefaults, storageDirectory: storageDirectory)
        self.application = application
        let window = ReaderWindow(
            contentRect: NSRect(x: 100, y: 100, width: 1120, height: 780),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        super.init(window: window)
        // Temporary reader runs never touch the owner's regular-window preference.
        placementName = windowPlacementName ?? (session.settingsDefaults == nil ? nil : "Monoleaf.Reader.RegularWindow")
        window.title = "Start"
        window.minSize = NSSize(width: 650, height: 400)
        window.tabbingMode = .preferred
        window.tabbingIdentifier = "Monoleaf-Documents"
        window.delegate = self
        window.contentViewController = NSHostingController(rootView: ReaderView(
            session: session,
            openFile: { [weak application] in
                application?.openFile(nil)
            },
            openFolder: { [weak application] in
                application?.openFolder(nil)
            }
        ))
        window.setContentSize(NSSize(width: 1120, height: 780))
        restoreWindowPlacement(window)
        session.updateSidebarAvailableWidth(window.contentLayoutRect.width)
        restoringWindowFrame = false
        window.togglePresentation = { [weak self] in
            self?.togglePresentation()
        }
        window.dismissTemporary = { [weak session] in
            guard let session, session.showFind
            else
            {
                return false
            }
            session.showFind = false
            return true
        }
        session.showStart = { [weak application] in
            application?.showStart(nil)
        }
        session.titleChanged = { [weak self, weak window, weak session, weak application] _ in
            if let file = session?.url
            {
                self?.pendingRecord = nil
                window?.title = DocumentPresentation.title(file)
                window?.representedURL = file
            }
            else
            {
                window?.title = session?.root?.path ?? "Start"
                window?.representedURL = session?.root
            }
            application?.saveTabs()
        }
        session.openNewTab = { [weak self, weak application] file, folder, fragment in
            let trail = self?.session.navigationForNewTab()
            let next = application?.createWindow(file: file, folder: folder, fragment: fragment, tabbedWith: self)
            if let trail
            {
                next?.session.navigation = trail
            }
        }
        session.printAction = { [weak self] in
            self?.printDocument()
        }
        session.exportAction = { [weak session, weak application] options, destination in
            guard let session
            else
            {
                return
            }
            application?.performReadingExport(session, options: options, destination: destination)
        }
    }

    required init?(coder: NSCoder)
    {
        nil
    }

    @objc func copyDocumentPath(_ sender: Any?)
    {
        if let file = session.url
        {
            session.copy(file.path)
        }
    }

    func togglePresentation()
    {
        guard let window
        else
        {
            return
        }
        if let frame = savedFrame, let style = savedStyle
        {
            window.styleMask = style
            window.level = savedLevel ?? .normal
            window.hidesOnDeactivate = false
            let visible = window.screen?.visibleFrame ?? frame
            var restored = frame
            restored.size.width = min(frame.width, visible.width)
            restored.size.height = min(frame.height, visible.height)
            restored.origin.x = max(visible.minX, min(frame.minX, visible.maxX - restored.width))
            restored.origin.y = max(visible.minY, min(frame.minY, visible.maxY - restored.height))
            window.setFrame(restored, display: true)
            savedFrame = nil
            savedStyle = nil
            rememberWindowPlacement()
            return
        }
        let screen = NSScreen.screens.max
        { lhs, rhs in
            lhs.frame.intersection(window.frame).area < rhs.frame.intersection(window.frame).area
        } ?? window.screen ?? NSScreen.main
        guard let screen
        else
        {
            return
        }
        rememberWindowPlacement()
        savedFrame = window.frame
        savedStyle = window.styleMask
        savedLevel = window.level
        window.styleMask = [.borderless, .resizable]
        window.level = NSWindow.Level(rawValue: NSWindow.Level.mainMenu.rawValue + 1)
        window.hidesOnDeactivate = true
        window.setFrame(screen.frame, display: true)
    }

    private func restoreWindowPlacement(_ window: NSWindow)
    {
        guard let main = NSScreen.main
        else
        {
            return
        }
        let settings = session.windowPlacementSettings
        guard settings.restorePosition || settings.restoreSize,
              let placementName, window.setFrameUsingName(placementName)
        else
        {
            window.setFrame(main.visibleFrame, display: false)
            return
        }
        let saved = window.frame
        let screen = settings.restorePosition ? NSScreen.screens.max
        { lhs, rhs in
            lhs.visibleFrame.intersection(saved).area < rhs.visibleFrame.intersection(saved).area
        } ?? main : main
        window.setFrame(restoredFrame(saved, visible: screen.visibleFrame), display: false)
    }

    private func restoredFrame(_ saved: NSRect, visible: NSRect) -> NSRect
    {
        let settings = session.windowPlacementSettings
        var frame = visible
        if settings.restoreSize
        {
            frame.size.width = min(saved.width, visible.width)
            frame.size.height = min(saved.height, visible.height)
        }
        frame.origin.x = settings.restorePosition ? saved.minX : visible.midX - frame.width / 2
        frame.origin.y = settings.restorePosition ? saved.minY : visible.midY - frame.height / 2
        frame.origin.x = max(visible.minX, min(frame.minX, visible.maxX - frame.width))
        frame.origin.y = max(visible.minY, min(frame.minY, visible.maxY - frame.height))
        return frame
    }

    private func rememberWindowPlacement()
    {
        guard !restoringWindowFrame, !nativeFullScreenTransition, savedFrame == nil,
              let placementName, let window, window.isVisible, !window.isMiniaturized,
              !window.styleMask.contains(.fullScreen), window.styleMask.contains(.titled),
              window.tabGroup == nil || window.tabGroup?.selectedWindow === window
        else
        {
            return
        }
        window.saveFrame(usingName: placementName)
    }

    func windowDidMove(_ notification: Notification)
    {
        rememberWindowPlacement()
    }

    func windowDidResize(_ notification: Notification)
    {
        rememberWindowPlacement()
        if let window
        {
            session.updateSidebarAvailableWidth(window.contentLayoutRect.width)
        }
    }

    func windowWillStartLiveResize(_ notification: Notification)
    {
        session.sidebarWindowResizing = true
    }

    func windowDidEndLiveResize(_ notification: Notification)
    {
        session.sidebarWindowResizing = false
        if let window
        {
            session.updateSidebarAvailableWidth(window.contentLayoutRect.width)
        }
    }

    func windowWillEnterFullScreen(_ notification: Notification)
    {
        rememberWindowPlacement()
        nativeFullScreenTransition = true
    }

    func windowWillExitFullScreen(_ notification: Notification)
    {
        nativeFullScreenTransition = true
    }

    func windowDidExitFullScreen(_ notification: Notification)
    {
        nativeFullScreenTransition = false
        rememberWindowPlacement()
    }

    func windowDidFailToEnterFullScreen(_ window: NSWindow)
    {
        nativeFullScreenTransition = false
        rememberWindowPlacement()
    }

    func windowShouldClose(_ sender: NSWindow) -> Bool
    {
        if allowClose ||
            (session.annotations.pending == 0 && !session.annotations.notesDirty && !session.annotations.hasFailedEdits)
        {
            return true
        }
        Task
        {
            if await session.annotations.drain()
            {
                allowClose = true
                sender.performClose(nil)
            }
        }
        return false
    }

    func windowWillClose(_ notification: Notification)
    {
        suspensionTask?.cancel()
        tabSelectionObservation = nil
        session.close()
        application?.controllers.removeAll
        {
            $0 === self
        }
        application?.saveTabs()
    }

    override func showWindow(_ sender: Any?)
    {
        super.showWindow(sender)
        // Showing a restored tab must select and load it even without a new key-window notification.
        if let window, let group = window.tabGroup
        {
            group.selectedWindow = window
        }
        application?.controllers.forEach
        {
            $0.trackTabGroup()
        }
        activateSession()
    }

    func windowDidBecomeKey(_ notification: Notification)
    {
        activateSession()
    }

    private func activateSession()
    {
        guard application?.restoringTabs != true
        else
        {
            return
        }
        application?.selectedController = self
        suspensionTask?.cancel()
        session.isSuspended = false
        if let pendingRecord, session.url == nil, !session.isLoading
        {
            session.reopen(pendingRecord)
        }
    }

    func windowDidResignKey(_ notification: Notification)
    {
        trackTabGroup()
        scheduleSuspension()
    }

    func windowDidUpdate(_ notification: Notification)
    {
        trackTabGroup()
    }

    private func trackTabGroup()
    {
        guard let group = window?.tabGroup
        else
        {
            tabSelectionObservation = nil
            observedTabGroup = nil
            return
        }
        guard group !== observedTabGroup
        else
        {
            return
        }
        observedTabGroup = group
        tabSelectionObservation = group.observe(\.selectedWindow, options: [.new])
        { [weak self] _, _ in
            Task
            { @MainActor [weak self] in
                self?.tabSelectionChanged()
            }
        }
        tabSelectionChanged()
    }

    private func tabSelectionChanged()
    {
        if window?.tabGroup?.selectedWindow === window
        {
            activateSession()
        }
        else
        {
            scheduleSuspension()
        }
    }

    private func scheduleSuspension()
    {
        suspensionTask?.cancel()
        suspensionTask = Task
        { @MainActor [weak self] in
            do
            {
                try await Task.sleep(for: .seconds(1))
            }
            catch
            {
                return
            }
            guard let self, let window,
                  let group = window.tabGroup, group.selectedWindow !== window
            else
            {
                return
            }
            session.checkpoint()
            session.isSuspended = true
            session.rendererReady = false
        }
    }

    func printDocument()
    {
        guard let view = session.webView, let window
        else
        {
            return
        }
        guard let info = printInformation()
        else
        {
            return
        }
        let operation = view.printOperation(with: info)
        let ticket = session.documentEpoch
        printJob = ReaderPrintJob(operation: operation)
        { [weak self] _ in
            guard let self
            else
            {
                return
            }
            if session.documentEpoch == ticket
            {
                session.command(["type": "afterPrint"])
            }
            printJob = nil
        }
        printJob?.start(window: window)
    }

    private func printInformation() -> NSPrintInfo?
    {
        guard let info = NSPrintInfo.shared.copy() as? NSPrintInfo
        else
        {
            return nil
        }
        let paper = session.paperLayout
        if session.preferences.paperSize != "system"
        {
            info.orientation = .portrait
            info.paperSize = NSSize(width: paper.widthPoints, height: paper.heightPoints)
        }
        info.topMargin = paper.marginPoints
        info.bottomMargin = paper.marginPoints
        info.leftMargin = paper.marginPoints
        info.rightMargin = paper.marginPoints
        return info
    }
}

private extension NSRect
{
    var area: CGFloat
    {
        isNull ? 0 : width * height
    }
}
