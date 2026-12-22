// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: 9c7ffef3-390a-407c-85c4-80e909b95a8f
// Created: 2026
// COMPONENT: Monoleaf native UI
// PURPOSE: Own native reading state, cancellable loads, history, and navigation policy.
// RELATES: Monoleaf product and implementation specifications
// FLOW: Native command -> session -> validated renderer bridge.

import Foundation
import Combine
import SwiftUI
import WebKit
import OSLog
#if os(macOS)
import AppKit
#else
import UIKit
#endif

/// The main actor owns presentation, while file and database operations run outside the UI path.
@MainActor
final class ReaderSession: ObservableObject
{
    let previewSettings: LinkPreviewSettings
    private var previewChanges: AnyCancellable?
    let remoteSettings: RemoteContentSettings
    let attributionSettings: AnnotationAttributionSettings
    let windowPlacementSettings: WindowPlacementSettings
    let sidebarSettings: SidebarLayoutSettings
    var restoringSidebarLayout = false
    var rememberedSidebarLayout: SidebarLayout?
    var requestedSidebarLayout = SidebarLayout()
    var sidebarAvailableWidth = Double.infinity
    var sidebarWindowResizing = false
    var sidebarWidthSaveTask: Task<Void, Never>?
    var sidebarWidthsDirty = false
    var compactNavigation = false
    private var remoteChanges: AnyCancellable?
    var remoteSource: URL?
    var remoteImageDirectory: URL
    {
        importDirectory.deletingLastPathComponent().appendingPathComponent("Remote Images")
    }

    let library: ReadingLibrary
    let annotations: AnnotationController
    let workspaces: WorkspaceLibrary
    @Published var url: URL?
    @Published var root: URL?
    var outlineGutterSample = ""
    @Published var outline: [NavigationEntry] = []
    {
        didSet { outlineGutterSample = NavigationEntry.gutterSample(in: outline) }
    }

    @Published var links: [DocumentLink] = []
    @Published var history: [ReadingState] = []
    @Published var entries: [FolderEntry] = []
    @Published var section = "Files"
    {
        didSet
        {
            if section != oldValue
            {
                sidebarLayoutDidChange()
            }
        }
    }

    @Published var message = "Open a Markdown file or folder to begin."
    @Published var isLoading = false
    @Published var showReadingLibrary = false
    var showStart: (() -> Void)?
    @Published var showSettings = false
    {
        didSet
        {
            if showSettings
            {
                refreshSettingsDefaults()
            }
        }
    }

    #if os(macOS)
    @Published var settingsCategory: ReaderSettingsCategory? = .appearance
    #else
    @Published var settingsCategory: ReaderSettingsCategory?
    #endif
    @Published var showURLImport = false
    let importDirectory: URL
    var remoteImportTask: Task<Void, Never>?
    var remoteImportGeneration = UUID()
    @Published var showExportOptions = false
    @Published var pendingExportCleanup: ReadingCleanupSnapshot?
    @Published var showFind = false
    @Published var query = ""
    @Published var historyQuery = ""
    @Published var currentPage = 1
    @Published var totalPages = 1
    var applyingPreferences = false
    @Published var preferences = ReaderPreferences()
    {
        didSet
        {
            if preferences != oldValue
            {
                updatePreferences()
            }
        }
    }

    @Published var showSidebar = true
    {
        didSet
        {
            if showSidebar != oldValue
            {
                sidebarLayoutDidChange(leadingVisibilityChanged: true)
            }
        }
    }

    @Published var rendererReady = false
    @Published var readerZoom = 1.0
    @Published var isSuspended = false
    weak var webView: WKWebView?
    var openNewTab: ((URL, URL?, String?) -> Void)?
    var titleChanged: ((String) -> Void)?
    var printAction: (() -> Void)?
    var clipboardGeneration = UUID()
    var exportAction: ((ReadingExportOptions, ReadingExportDestination) -> Void)?
    var smokeRendered: (() -> Void)?
    var state: ReadingState?
    var store: HistoryStore?
    let settingsDefaults: UserDefaults?
    var generation = UUID()
    var scopes: [URL] = []
    var navigation = ReadingNavigationHistory()
    @Published var navigationInFlight = false
    var forgotten = false
    private let logger = Logger(subsystem: "us.outcrop.Monoleaf", category: "Reader")
    var watcher: DocumentWatcher?
    @Published var hasExternalChanges = false
    @Published var referenceIndexTruncated = false
    var referenceIndex: WorkspaceFileIndex?
    var referenceTask: Task<Void, Never>?
    var appliedFileLinks = false
    var appliedSectionLinks = false
    var lastCopyRequest: [String: Any] = [:]
    var documentEpoch: String
    {
        generation.uuidString
    }

    init(defaults: UserDefaults? = nil, storageDirectory: URL? = nil, workspaceLibrary: WorkspaceLibrary? = nil)
    {
        let arguments = ProcessInfo.processInfo.arguments
        let temporary = arguments.contains("--smoke-test") || arguments.contains("--demo")
        // Injected test stores survive relaunch without reading the normal application container.
        let base = storageDirectory ?? (temporary ? FileManager.default.temporaryDirectory
            .appendingPathComponent("monoleaf-smoke-\(UUID().uuidString)") :
            ReadingDataDirectory.canonical(in: .applicationSupportDirectory))
        let failure = Self.prepareStorage(temporary: temporary, override: storageDirectory)
        annotations = AnnotationController(
            databaseURL: base.appendingPathComponent("annotations.sqlite"), initializationError: failure
        )
        workspaces = workspaceLibrary ?? WorkspaceLibrary.shared
        library = ReadingLibrary(store: annotations.store, workspaces: workspaces, startupError: annotations.error)
        importDirectory = base.appendingPathComponent("Imported Documents")
        settingsDefaults = defaults ?? (temporary ? nil : UserDefaults.standard)
        previewSettings = LinkPreviewSettings(defaults: settingsDefaults)
        remoteSettings = RemoteContentSettings(defaults: settingsDefaults)
        attributionSettings = AnnotationAttributionSettings(defaults: settingsDefaults)
        windowPlacementSettings = WindowPlacementSettings(defaults: settingsDefaults)
        sidebarSettings = SidebarLayoutSettings(defaults: settingsDefaults)
        configureStore(base: base, failure: failure)
        observeRemoteSettings()
        previewChanges = previewSettings.$preferences.dropFirst().sink
        { [weak self] value in
            self?.command(["type": "previewPreferences", "value": self?.dictionary(value) ?? [:]])
        }
        refreshHistory()
        bindAnnotations()
    }

    private func bindAnnotations()
    {
        annotations.sidebarLayoutChanged = { [weak self] visibilityChanged in
            self?.sidebarLayoutDidChange(trailingVisibilityChanged: visibilityChanged)
        }
        let attribution = attributionSettings
        annotations.identityProvider = { [weak attribution] in
            attribution?.policy.identity
        }
        annotations.changed = { [weak self] in
            self?.sendAnnotations()
        }
        annotations.commentChanged = { [weak self] annotation in
            self?.command(["type": "annotationComment", "id": annotation.id, "comment": annotation.comment])
        }
    }

    private static func prepareStorage(temporary: Bool, override: URL?) -> Error?
    {
        guard !temporary, override == nil
        else
        {
            return nil
        }
        do
        {
            _ = try ReadingDataDirectory.prepare(in: .applicationSupportDirectory)
            return nil
        }
        catch
        {
            return error
        }
    }

    private func configureStore(base: URL, failure: Error?)
    {
        // App preferences remain available even if reading-history storage cannot open.
        refreshSettingsDefaults()
        do
        {
            if let failure
            {
                throw failure
            }
            store = try HistoryStore(url: base.appendingPathComponent("history.sqlite"))
        }
        catch
        {
            logger.error("Reading-data storage initialization failed")
            message = failure?.localizedDescription ?? ReaderFailure.invalidStore.localizedDescription
        }
    }

    private func observeRemoteSettings()
    {
        remoteChanges = remoteSettings.$policy.dropFirst().sink
        { [weak self] _ in
            guard let self
            else
            {
                return
            }
            if remoteImportTask != nil
            {
                cancelRemoteImport()
                isLoading = false
                message = "Remote loading settings changed. Open the URL again to use the new settings."
            }
            command(["type": "resources"])
        }
    }

    /// Opening a document is the only operation that creates or updates its visit record.
    func open(
        _ file: URL,
        folder: URL? = nil,
        fragment: String? = nil,
        addHistory: Bool = true,
        resume: ReadingState? = nil,
        restoringNavigation: ReadingNavigationHistory? = nil
    )
    {
        cancelRemoteImport()
        flushSidebarWidthChanges()
        checkpoint()
        let origin = state
        let originView = webView
        let previousGeneration = generation
        generation = UUID()
        let ticket = generation
        isLoading = true
        forgotten = false
        retainScope(file)
        if let folder
        {
            retainScope(folder)
        }
        Task
        {
            guard await annotations.drain()
            else
            {
                guard ticket == generation
                else
                {
                    return
                }
                generation = previousGeneration
                message = annotations.error ?? "The reading notes could not be saved."
                isLoading = false
                return
            }
            do
            {
                let departure = await captureNavigationState(
                    base: origin,
                    view: originView,
                    epoch: previousGeneration.uuidString
                )
                guard ticket == generation
                else
                {
                    return
                }
                let store = self.store
                let imports = importDirectory
                let result = try await Task.detached(priority: .userInitiated)
                {
                    let identity = try DocumentAccess.identity(file)
                    _ = try file.resourceValues(forKeys: [.fileSizeKey])
                    return (
                        identity,
                        try store?.state(id: identity, path: file.path),
                        RemoteMarkdownLoader.origin(of: file, cache: imports)
                    )
                }.value
                guard ticket == generation
                else
                {
                    return
                }
                self.url = file
                remoteSource = result.2
                annotations.open(document: result.0, path: file.standardizedFileURL.path)
                #if os(iOS)
                root = DocumentAccess.readerRoot(for: file, grantedFolder: folder, appDocuments: .documentsDirectory)
                #else
                root = folder ?? file
                #endif
                state = ReadingState.latestForRestore(snapshot: resume, stored: result.1) ?? ReadingState(
                    id: result.0,
                    path: file.path,
                    accessedAt: Date().timeIntervalSince1970
                )
                state?.path = file.path
                state?.id = result.0
                state?.accessedAt = Date().timeIntervalSince1970
                state?.rootPath = root?.path
                state?.bookmark = bookmark(file)
                state?.rootBookmark = root.flatMap(bookmark)
                readerZoom = ReaderPreferences.bound(state?.zoom ?? 1, 0.5 ... 3, fallback: 1)
                restorePreferences(ReaderPreferences.forDocument(
                    saved: state?.preferences,
                    defaultsData: settingsDefaults?.data(forKey: "reader-defaults")
                ))
                let workspace = root != file ? try? await workspaces.find(folder: root ?? file) : nil
                guard ticket == generation
                else
                {
                    return
                }
                restoreSidebarLayout(file: state?.sidebarLayout, workspace: workspace?.sidebarLayout)
                if let fragment
                {
                    state?.anchor = fragment
                    state?.offset = 0
                }
                if var restoringNavigation
                {
                    if let state
                    {
                        restoringNavigation.updateCurrent(state)
                    }
                    navigation = restoringNavigation
                }
                else if addHistory, let state
                {
                    navigation.record(state, from: departure)
                }
                objectWillChange.send()
                titleChanged?(file.lastPathComponent)
                outline = []
                links = []
                if let root, root != file
                {
                    await loadFolder(root)
                }
                await prepareImplicitReferences()
                guard ticket == generation
                else
                {
                    return
                }
                if rendererReady
                {
                    loadRenderer()
                }
                guard ticket == generation
                else
                {
                    return
                }
                checkpoint()
                releaseUnusedScopes(keeping: [file, root ?? file])
                rememberWorkspace()
                watch(file)
                logger.info("Opened local document")
            }
            catch
            {
                guard ticket == generation
                else
                {
                    return
                }
                if url?.path == origin?.path
                {
                    generation = previousGeneration
                }
                fail(error)
            }
        }
    }

    func loadRenderer()
    {
        guard url != nil
        else
        {
            return
        }
        appliedFileLinks = preferences.implicitFileLinks
        appliedSectionLinks = preferences.implicitSectionLinks
        command(["type": "preferences", "value": rendererPreferences()])
        command([
            "type": "load",
            "references": rendererReferences(),
            "anchor": state?.anchor ?? "",
            "offset": state?.offset ?? 0,
            "progress": state?.progress ?? 0,
            "zoom": state?.zoom ?? 1,
            "epoch": documentEpoch
        ])
    }

    func command(_ value: [String: Any])
    {
        webView?.callAsyncJavaScript(
            "window.Monoleaf.command(command)",
            arguments: ["command": value],
            in: nil,
            in: .page
        )
        { [weak self] result in
            if case .failure = result
            {
                self?.message = "The document renderer is not ready. Try reopening the document."
            }
        }
    }

    func receive(_ message: [String: Any])
    {
        guard let type = message["type"] as? String
        else
        {
            return
        }
        if type != "ready", message["epoch"] as? String != documentEpoch
        {
            return
        }
        switch type
        {
        case "ready": rendererReady = true
            loadRenderer()
        case "index": indexed(message)
        case "sections": updateOutline(message)
        case "visible": isLoading = false
            smokeRendered?()
        case "pages":
            totalPages = max(1, min(10000000, message["total"] as? Int ?? 1))
            currentPage = max(1, min(totalPages, message["current"] as? Int ?? 1))
        case "position": updatePosition(message)
        case "navigate":
            if let position = message["position"] as? [String: Any], let state
            {
                self.state = navigationState(position, base: state)
            }
            navigate(message["href"] as? String ?? "", newTab: message["newTab"] as? Bool ?? false)
        case "navigationJump": recordNavigationJump(message)
        case "preview": preview(message["href"] as? String ?? "", request: message["previewID"] as? Int ?? 0)
        case "previewSize":
            if let width = message["width"] as? Double, let height = message["height"] as? Double
            {
                previewSettings.remember(width: width, height: height)
            }
        case "copy": copy(message["href"] as? String ?? "")
        case "copyText":
            if let text = message["text"] as? String, ClipboardText.accepts(text)
            {
                copy(text)
            }
            else
            {
                self.message = "The selection is too large to copy. Select a smaller section."
            }
        case "copyPNG": copyPNG(message)
        case "selection": receiveSelection(message)
        case "quickAnnotation":
            receiveSelection(message)
            #if os(iOS)
            showSidebar = false
            #endif
            annotations.addSelection(focusComment: message["focusComment"] as? Bool ?? false)
        case "annotationStatus":
            let unresolved = Set((message["unresolved"] as? [String] ?? []).prefix(20000))
            if annotations.unresolvedIDs != unresolved
            {
                annotations.unresolvedIDs = unresolved
            }
        case "annotationSelected": annotations.selectAnnotation(message["id"] as? String ?? "")
        case "status": self.message = String((message["message"] as? String ?? "").prefix(500))
            isLoading = false
        case "printReady": printAction?()
        default: break
        }
    }

    private func updateOutline(_ data: [String: Any])
    {
        guard let entries = data["outline"], let encoded = try? JSONSerialization.data(withJSONObject: entries)
        else
        {
            return
        }
        outline = (try? JSONDecoder().decode([NavigationEntry].self, from: encoded)) ?? []
    }

    private func indexed(_ data: [String: Any])
    {
        guard let rawLinks = data["links"],
              let b = try? JSONSerialization.data(withJSONObject: rawLinks)
        else
        {
            return
        }
        updateOutline(data)
        links = (try? JSONDecoder().decode([DocumentLink].self, from: b)) ?? []
        sendAnnotations()
        message = "\(data["blocks"] as? Int ?? 0) blocks · \(Int(data["duration"] as? Double ?? 0)) ms to index"
    }

    private func updatePosition(_ data: [String: Any])
    {
        guard state != nil
        else
        {
            return
        }
        state?.anchor = String((data["anchor"] as? String ?? "").prefix(512))
        state?.offset = ReaderPreferences.bound(data["offset"] as? Double ?? 0, -100000 ... 100000, fallback: 0)
        state?.progress = ReaderPreferences.bound(data["progress"] as? Double ?? 0, 0 ... 1, fallback: 0)
        readerZoom = ReaderPreferences.bound(data["zoom"] as? Double ?? 1, 0.5 ... 3, fallback: 1)
        state?.zoom = readerZoom
        if let state
        {
            navigation.updateCurrent(state)
        }
        checkpoint()
    }

    func close()
    {
        flushSidebarWidthChanges()
        cancelRemoteImport()
        if var saved = state, !forgotten
        {
            saved.preferences = preferences
            saved.sidebarLayout = rememberedSidebarLayout
            saved.updatedAt = Date().timeIntervalSince1970
            do
            {
                try store?.record(saved)
            }
            catch
            {
                fail(ReaderFailure.invalidStore)
            }
        }
        watcher?.cancel()
        watcher = nil
        referenceTask?.cancel()
        referenceTask = nil
        for scope in scopes
        {
            scope.stopAccessingSecurityScopedResource()
        }
        scopes = []
    }

    func dictionary<T: Encodable>(_ value: T) -> [String: Any]
    {
        guard let data = try? JSONEncoder().encode(value)
        else
        {
            return [:]
        }
        return (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] ?? [:]
    }

    func fail(_ error: Error)
    {
        isLoading = false
        message = error.localizedDescription
        logger.error("Local reader operation failed")
    }
}
