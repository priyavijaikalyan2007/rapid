// SPDX-FileCopyrightText: 2026 Outcrop Inc
// SPDX-License-Identifier: GPL-3.0-or-later
// File GUID: 1b9fb7cb-63be-48ba-9c5f-48171dfeed58
// Created: 2026
// COMPONENT: Monoleaf mobile scene
// PURPOSE: Adapt document sessions, picker grants and background saves to phone and tablet navigation.
// FLOW: Platform event -> mobile tab coordinator -> reader session.
import SwiftUI
import UniformTypeIdentifiers

struct MobileReaderView: View
{
    @StateObject private var tabs = MobileReaderTabs()
    @State private var picker = false
    @State private var openingFolder = false
    @State private var preparedTestFixture = false
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    var body: some View
    {
        NavigationStack
        {
            ReaderView(session: tabs.current, openFile: {
                presentPicker(forFolder: false)
            }, openFolder: {
                presentPicker(forFolder: true)
            })
            // A WKWebView and its resource/message handlers belong to exactly one document session.
            .id(tabs.selection.selectedID)
            .navigationTitle(tabs.current.url?.lastPathComponent ?? "Monoleaf")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar
            {
                ToolbarItem(placement: .topBarLeading)
                {
                    documents
                }
            }
        }
        // One presenter owns both modes. A second importer on this view suppresses the first one.
        .fileImporter(
            isPresented: $picker,
            allowedContentTypes: openingFolder ? [.folder] : [.plainText],
            allowsMultipleSelection: !openingFolder,
            onCompletion: importDocuments
        )
        .onOpenURL
        { incoming in
            if incoming.isFileURL
            {
                tabs.newTab(file: incoming)
            }
            else
            {
                do
                {
                    let source = try RemoteMarkdownLocation.sharedURL(incoming)
                    if tabs.current.url != nil || tabs.current.root != nil
                    {
                        tabs.newTab()
                    }
                    tabs.current.beginRemoteImport(source.absoluteString)
                }
                catch
                {
                    tabs.current.message = error.localizedDescription
                }
            }
        }
        .onChange(of: scenePhase)
        { _, phase in
            if phase != .active
            {
                let background = UIApplication.shared.beginBackgroundTask()
                Task
                {
                    await tabs.checkpointAll()
                    if background != .invalid
                    {
                        UIApplication.shared.endBackgroundTask(background)
                    }
                }
            }
        }
        .onChange(of: horizontalSizeClass)
        { _, size in
            tabs.current.setCompactNavigation(size == .compact)
        }
        .onAppear(perform: prepareScene)
    }

    private func presentPicker(forFolder: Bool)
    {
        openingFolder = forFolder
        picker = true
    }

    private func importDocuments(_ result: Result<[URL], Error>)
    {
        guard case .success(let files) = result, let first = files.first
        else
        {
            return
        }
        if openingFolder
        {
            tabs.current.openWorkspace(first)
            return
        }
        tabs.current.open(first)
        for file in files.dropFirst()
        {
            tabs.newTab(file: file)
        }
    }

    private var documents: some View
    {
        Menu
        {
            ForEach(tabs.selection.ids, id: \.self)
            { id in
                if tabs.session(id) != nil
                {
                    Button
                    {
                        tabs.select(id)
                    } label: {
                        Label(
                            tabs.title(id),
                            systemImage: id == tabs.selection.selectedID ? "checkmark" : "doc"
                        )
                    }.accessibilityIdentifier("document-tab-" + id.uuidString)
                }
            }
            Divider()
            Button("Start Page")
            {
                tabs.showStart()
            }
            Button("Reading Library")
            {
                tabs.current.showReadingLibrary = true
            }
            Button("New Tab")
            {
                tabs.newTab()
                presentPicker(forFolder: false)
            }.keyboardShortcut("t")
            Button("Close Tab")
            {
                Task
                {
                    await tabs.closeCurrent()
                }
            }.keyboardShortcut("w").disabled(tabs.selection.ids.count == 1)
        } label: {
            Label("Documents", systemImage: "square.on.square")
        }
    }

    private func prepareScene()
    {
        tabs.current.setCompactNavigation(horizontalSizeClass == .compact)
        do
        {
            try FileManager.default.createDirectory(at: .documentsDirectory, withIntermediateDirectories: true)
        }
        catch
        {
            tabs.current.fail(error)
        }
        #if DEBUG
        guard !preparedTestFixture
        else
        {
            return
        }
        preparedTestFixture = true
        if ProcessInfo.processInfo.arguments.contains("--restore-tabs-test"), tabs.selection.ids.count > 1
        {
            return
        }
        do
        {
            if let folder = try MobileReviewFixture.create()
            {
                if ProcessInfo.processInfo.arguments.contains("--single-file-reference-test")
                {
                    let name = ProcessInfo.processInfo.arguments.contains("--paper-layout-test") ? "Paper.md" : "Welcome.md"
                    tabs.current.open(folder.appendingPathComponent(name))
                }
                else
                {
                    tabs.current.open(folder.appendingPathComponent("First.md"), folder: folder)
                }
            }
        }
        catch
        {
            tabs.current.fail(error)
        }
        #endif
    }
}
