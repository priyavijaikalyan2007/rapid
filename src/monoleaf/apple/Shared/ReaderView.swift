// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// Repository: rapid
// File GUID: a098e35d-df1c-435d-a822-ab6ba708abc7
// Created: 2026
// COMPONENT: Monoleaf native UI
// PURPOSE: Compose native toolbar, sidebar, search, and rendered-document surfaces.
// RELATES: ReaderSession.swift
// FLOW: Native view -> validated session -> document surface.

import SwiftUI
#if os(iOS)
import UIKit
#endif

/// Native window chrome surrounds a read-only document surface.
struct ReaderView: View
{
    @ObservedObject var session: ReaderSession
    @ObservedObject private var annotations: AnnotationController
    @AppStorage("appearance-mode") private var appearance = "system"
    @FocusState private var findFocused: Bool
    @State private var pendingExport: ReadingExportOptions?
    @State private var exportDestination = ReadingExportDestination.readingDataFile
    #if os(iOS)
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var exportDocument = MarkdownExportDocument(data: Data())
    @State private var showingExport = false
    @State private var exportName = "reading-notes"
    #endif
    var openFile: () -> Void
    var openFolder: () -> Void
    init(session: ReaderSession, openFile: @escaping () -> Void, openFolder: @escaping () -> Void)
    {
        self.session = session
        annotations = session.annotations
        self.openFile = openFile
        self.openFolder = openFolder
    }

    var body: some View
    {
        VStack(spacing: 0)
        {
            if session.showFind
            {
                #if os(iOS)
                MobileFindBar(session: session)
                #else
                HStack
                {
                    TextField("Find in document", text: $session.query).textFieldStyle(.roundedBorder)
                        .focused($findFocused)
                        .onSubmit
                        {
                            session.command(["type": "find", "query": session.query])
                        }
                    Button("Find")
                    {
                        session.command(["type": "find", "query": session.query])
                    }
                    Button("Previous")
                    {
                        session.command(["type": "next", "direction": -1])
                    }
                    Button("Next")
                    {
                        session.command(["type": "next", "direction": 1])
                    }
                    Button("Done")
                    {
                        session.showFind = false
                    }
                }.padding(8)
                #endif
            }
            navigation
            Divider()
            HStack
            {
                if session.isLoading
                {
                    ProgressView().controlSize(.small)
                }
                if annotations.canUndoExportCleanup
                {
                    Button("Undo Cleanup")
                    {
                        annotations.undoExportCleanup()
                    }
                    .accessibilityIdentifier("undo-export-cleanup")
                }
                Text(session.message).font(.caption).foregroundStyle(.secondary).lineLimit(2)
                Spacer()
                if session.url != nil
                {
                    Text("Page \(session.currentPage) of ~\(session.totalPages)")
                        .font(.caption).monospacedDigit().foregroundStyle(.secondary)
                        .help("Estimated from paper size and current layout. Printed page breaks can differ.")
                }
            }.padding(.horizontal, 10).padding(.vertical, 5)
        }
        .toolbar
        {
            #if os(macOS)
            ToolbarItemGroup
            {
                Button
                {
                    session.showStart?()
                } label: {
                    Label("Start Page", systemImage: "house")
                }
                DocumentLocationView(session: session)
                Button
                {
                    session.refresh()
                }
                label: {
                    Label("Refresh", systemImage: "arrow.clockwise")
                }
                .disabled(session.url == nil)
                .help(session
                    .hasExternalChanges ? "The file changed. Refresh to read the latest content." :
                    "Reload this document")
                Button
                {
                    session.showSidebar.toggle()
                } label: {
                    Label("Sidebar", systemImage: "sidebar.left")
                }
                Button
                {
                    session.go(-1)
                } label: {
                    Label("Back", systemImage: "chevron.left")
                }
                Button
                {
                    session.go(1)
                } label: {
                    Label("Forward", systemImage: "chevron.right")
                }
                Button(action: openFile)
                {
                    Label("Open", systemImage: "doc")
                }
                Button
                {
                    annotations.shown.toggle()
                } label: {
                    Label("Notes and Annotations", systemImage: "sidebar.right")
                }
                Menu
                {
                    Button("Pageless")
                    {
                        session.setLayout("pageless")
                    }
                    Button("Pages")
                    {
                        session.setLayout("pages")
                    }
                } label: {
                    Label("Reading Layout", systemImage: "rectangle.split.1x2")
                }.help("Switch between Pages and Pageless")
                ReaderAppearanceControl()
                Button
                {
                    session.showSettings = true
                } label: {
                    Label("Settings", systemImage: "textformat.size")
                }
            }
            #else
            MobileReaderToolbar(session: session, openFile: openFile, openFolder: openFolder)
            {
                exportCopy()
            }
            #endif
        }
        .sheet(isPresented: $session.showReadingLibrary)
        {
            VStack(alignment: .trailing)
            {
                Button("Done")
                {
                    session.showReadingLibrary = false
                }.keyboardShortcut(.cancelAction)
                ReadingLibraryView(session: session, library: session.library)
            }.padding().frame(minWidth: 280, minHeight: 350)
            #if os(macOS)
            .frame(width: 700, height: 600)
            #endif
        }
        .preferredColorScheme(appearance == "dark" ? .dark : appearance == "light" ? .light : nil)
        #if os(macOS)
        .inspector(isPresented: session.inspectorPresentation)
        {
            AnnotationInspector(session: session, controller: annotations)
                .inspectorColumnWidth(min: 260, ideal: session.sidebarSizing.rightWidth, max: 480)
                .background(SidebarWidthProbe(session: session, leading: false))
        }
        #endif
        .onChange(of: appearance)
        { _, value in
            session.command(["type": "appearance", "mode": value])
        }
        .onChange(of: session.rendererReady)
        { _, ready in
            if ready
            {
                session.command(["type": "appearance", "mode": appearance])
            }
        }
        #if os(iOS)
        .onGeometryChange(for: Double.self, of: {
            Double($0.size.width)
        })
        { width in
            session.updateSidebarAvailableWidth(width)
        }
        #endif
        .onChange(of: session.showFind)
        { _, value in
            findFocused = value
        }
        .sheet(isPresented: $session.showSettings)
        {
            ReaderSettings(session: session)
        }
        .sheet(isPresented: $session.showURLImport)
        {
            RemoteImportView(session: session)
        }
        .alert("Clear exported reading data?", isPresented: Binding(get: {
            session.pendingExportCleanup != nil
        }, set: {
            if !$0
            {
                session.pendingExportCleanup = nil
            }
        }), presenting: session.pendingExportCleanup)
        { snapshot in
            Button("Clear from Monoleaf", role: .destructive)
            {
                Task
                {
                    await session.clearExportedData(snapshot)
                }
            }
            Button("Keep in Monoleaf", role: .cancel)
            {
                session.pendingExportCleanup = nil
            }
        }
        message: { snapshot in
            Text(
                """
                The selected notes and annotations were written to \(snapshot.filename). Clear those exported \
                items from the app? Newer edits are kept.
                """
            )
        }
        .sheet(isPresented: $session.showExportOptions, onDismiss: performPendingExport)
        {
            ReadingExportView(
                cleanupPolicy: $session.preferences.exportCleanup,
                options: $session.preferences.exportOptions,
                destination: $session.preferences.exportDestination
            )
            { options, destination in
                pendingExport = options
                exportDestination = destination
                session.showExportOptions = false
            }
            cancel: {
                session.showExportOptions = false
            }
        }
        #if os(iOS)
        .fileExporter(
            isPresented: $showingExport,
            document: exportDocument,
            contentType: MarkdownExportDocument.writableContentTypes[0],
            defaultFilename: exportName
        )
        { result in
            switch result
            {
            case .success: session.message = "Exported a copy. The original Markdown is unchanged."
            case .failure(let error): session.message = error.localizedDescription
            }
        }
        .onAppear
        {
            session.printAction = {
                guard let webView = session.webView
                else
                {
                    return
                }
                let printer = UIPrintInteractionController.shared
                let paperDelegate = ReaderPrintDelegate(paper: session.paperLayout)
                printer.delegate = paperDelegate
                printer.printFormatter = webView.viewPrintFormatter()
                printer.present(animated: true)
                { _, _, _ in
                    withExtendedLifetime(paperDelegate)
                    {
                    }
                    printer.delegate = nil
                    session.command(["type": "afterPrint"])
                }
            }
        }
        #endif
    }

    @ViewBuilder private var navigation: some View
    {
        #if os(iOS)
        if horizontalSizeClass == .compact
        {
            inspectedDocument
                .sheet(isPresented: $session.showSidebar)
                {
                    NavigationStack
                    {
                        SidebarView(session: session, openFolder: openFolder)
                            .navigationTitle("Navigation")
                            .toolbar
                            {
                                Button("Done")
                                {
                                    session.showSidebar = false
                                }
                            }
                    }.presentationDetents([.large])
                }
                .onChange(of: session.url)
                { _, _ in
                    session.hideSidebarPresentation(leftOnly: true)
                }
        }
        else
        {
            splitNavigation
        }
        #else
        splitNavigation
        #endif
    }

    private var splitNavigation: some View
    {
        NavigationSplitView(columnVisibility: session.navigationPresentation)
        {
            SidebarView(session: session, openFolder: openFolder)
                .navigationSplitViewColumnWidth(min: 250, ideal: session.sidebarSizing.leftWidth, max: 420)
                #if os(macOS)
                .background(SidebarWidthProbe(session: session, leading: true))
                #endif
        }
        detail: {
            inspectedDocument
        }
        .navigationSplitViewStyle(.balanced)
        #if os(iOS)
        .toolbar(removing: .sidebarToggle)
        #endif
    }

    @ViewBuilder private var inspectedDocument: some View
    {
        #if os(iOS)
        if horizontalSizeClass == .regular
        {
            // Keep the tablet pane inline. A modal inspector can dismiss when its text view opens the keyboard.
            GeometryReader
            { geometry in
                HStack(spacing: 0)
                {
                    document.frame(maxWidth: .infinity, maxHeight: .infinity)
                    if annotations.shown
                    {
                        Divider()
                        AnnotationInspector(session: session, controller: annotations)
                            .frame(width: min(session.sidebarSizing.rightWidth, max(260, geometry.size.width * 0.48)))
                    }
                }
            }
        }
        else
        {
            document.inspector(isPresented: session.inspectorPresentation)
            {
                AnnotationInspector(session: session, controller: annotations)
            }
        }
        #else
        document
        #endif
    }

    private var document: some View
    {
        ZStack
        {
            if session.isSuspended || session.url == nil
            {
                Color.clear
            }
            else
            {
                ReaderWebView(session: session)
            }
            if session.url == nil && !session.isSuspended
            {
                if session.root == nil
                {
                    ReaderStartView(
                        session: session,
                        workspaces: session.workspaces,
                        openFile: openFile,
                        openFolder: openFolder
                    )
                }
                else
                {
                    ContentUnavailableView(
                        "Select a Markdown file",
                        systemImage: "folder",
                        description: Text("Select a file in Files, or open a Markdown file.")
                    )
                }
            }
        }
    }

    private func performPendingExport()
    {
        guard let options = pendingExport
        else
        {
            return
        }
        pendingExport = nil
        #if os(macOS)
        session.exportAction?(options, exportDestination)
        #else
        exportCopy(options: options)
        #endif
    }

    #if os(iOS)
    private func exportCopy(options: ReadingExportOptions = ReadingExportOptions())
    {
        guard let source = session.url
        else
        {
            return
        }
        Task
        {
            guard await annotations.drain()
            else
            {
                return
            }
            do
            {
                let needsSource = !options.dataOnly || (options.includeAnnotations && !annotations.records.isEmpty)
                let notes = try await session.readingNotesForExport(
                    includeAnnotations: options.includeAnnotations,
                    requireSource: needsSource
                )
                let data = try await Task.detached(priority: .userInitiated)
                {
                    let text = needsSource ? String(decoding: try DocumentAccess.read(source), as: UTF8.self) : ""
                    return Data(try options.render(source: text, notes: notes).utf8)
                }.value
                exportDocument = MarkdownExportDocument(data: data)
                exportName = source.deletingPathExtension().lastPathComponent +
                    (options.dataOnly ? "-reading-data" : "-reading-notes")
                showingExport = true
            }
            catch
            {
                session.message = error.localizedDescription
            }
        }
    }
    #endif
}
